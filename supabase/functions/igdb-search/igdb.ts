import { createClient } from "npm:@supabase/supabase-js@2";

export const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

export type PlatformGroupKey = "pc" | "playstation" | "xbox" | "switch";

export const VALID_PLATFORM_GROUPS: readonly PlatformGroupKey[] = [
  "pc",
  "playstation",
  "xbox",
  "switch",
];

export interface NormalizedPlatform {
  id: number;
  name: string;
  abbreviation?: string;
}

export interface NormalizedGame {
  igdb_id: number;
  title: string;
  cover_url: string | null;
  summary: string;
  platforms: NormalizedPlatform[];
  genres: string[];
  developer: string | null;
  release_date: string | null;
  cached_at: string;
}

export class IgdbConfigError extends Error {
  constructor(message = "igdb_not_configured") {
    super(message);
    this.name = "IgdbConfigError";
  }
}

export class IgdbUnavailableError extends Error {
  constructor(message = "igdb_unavailable") {
    super(message);
    this.name = "IgdbUnavailableError";
  }
}

export function jsonResponse(
  body: Record<string, unknown>,
  status = 200,
): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}

export function createServiceClient() {
  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !serviceRoleKey) {
    throw new Error("server_misconfigured");
  }
  return createClient(supabaseUrl, serviceRoleKey, {
    auth: {
      autoRefreshToken: false,
      persistSession: false,
    },
  });
}

export function getIgdbCredentials(): {
  clientId: string;
  clientSecret: string;
} {
  const clientId = (Deno.env.get("IGDB_CLIENT_ID") ?? "").trim();
  const clientSecret = (Deno.env.get("IGDB_CLIENT_SECRET") ?? "").trim();
  if (!clientId || !clientSecret) {
    throw new IgdbConfigError();
  }
  return { clientId, clientSecret };
}

async function fetchNewTwitchToken(
  clientId: string,
  clientSecret: string,
): Promise<{ accessToken: string; expiresAtIso: string }> {
  const params = new URLSearchParams({
    client_id: clientId,
    client_secret: clientSecret,
    grant_type: "client_credentials",
  });

  let resp: Response;
  try {
    resp = await fetch(
      `https://id.twitch.tv/oauth2/token?${params.toString()}`,
      { method: "POST" },
    );
  } catch {
    throw new IgdbUnavailableError("twitch_token_network_error");
  }

  if (!resp.ok) {
    throw new IgdbUnavailableError(`twitch_token_http_${resp.status}`);
  }

  const data = (await resp.json()) as {
    access_token?: string;
    expires_in?: number;
  };
  if (!data.access_token) {
    throw new IgdbUnavailableError("twitch_token_missing");
  }

  const expiresInSeconds = Math.max(60, (data.expires_in ?? 3600) - 120);
  const expiresAtIso = new Date(
    Date.now() + expiresInSeconds * 1000,
  ).toISOString();

  return {
    accessToken: data.access_token,
    expiresAtIso,
  };
}

async function getAccessToken(
  adminClient: ReturnType<typeof createServiceClient>,
  creds: { clientId: string; clientSecret: string },
  forceRefresh = false,
): Promise<string> {
  if (!forceRefresh) {
    const { data } = await adminClient.rpc("_igdb_get_token");
    const row = Array.isArray(data) ? data[0] : null;
    if (
      row &&
      typeof row.access_token === "string" &&
      typeof row.expires_at === "string"
    ) {
      const expiresAtMs = Date.parse(row.expires_at);
      if (Number.isFinite(expiresAtMs) && expiresAtMs > Date.now() + 60_000) {
        return row.access_token;
      }
    }
  }

  const fresh = await fetchNewTwitchToken(creds.clientId, creds.clientSecret);
  await adminClient.rpc("_igdb_save_token", {
    p_access_token: fresh.accessToken,
    p_expires_at: fresh.expiresAtIso,
  });
  return fresh.accessToken;
}

async function respectIgdbRateLimit(
  adminClient: ReturnType<typeof createServiceClient>,
): Promise<void> {
  const { data } = await adminClient.rpc("_igdb_acquire_wait_ms");
  const waitMs = typeof data === "number" ? data : 0;
  if (waitMs > 0) {
    await new Promise((resolve) => setTimeout(resolve, Math.min(waitMs, 2000)));
  }
}

export async function igdbPost<T>(
  adminClient: ReturnType<typeof createServiceClient>,
  creds: { clientId: string; clientSecret: string },
  endpoint: string,
  apicalypseBody: string,
): Promise<T[]> {
  let token = await getAccessToken(adminClient, creds, false);

  for (let attempt = 0; attempt < 2; attempt++) {
    await respectIgdbRateLimit(adminClient);

    let resp: Response;
    try {
      resp = await fetch(`https://api.igdb.com/v4/${endpoint}`, {
        method: "POST",
        headers: {
          "Client-ID": creds.clientId,
          Authorization: `Bearer ${token}`,
          Accept: "application/json",
          "Content-Type": "text/plain",
        },
        body: apicalypseBody,
      });
    } catch {
      throw new IgdbUnavailableError("igdb_network_error");
    }

    if (resp.status === 401 && attempt === 0) {
      token = await getAccessToken(adminClient, creds, true);
      continue;
    }

    if (!resp.ok) {
      throw new IgdbUnavailableError(`igdb_http_${resp.status}`);
    }

    const parsed = await resp.json();
    return Array.isArray(parsed) ? (parsed as T[]) : [];
  }

  throw new IgdbUnavailableError("igdb_auth_retry_failed");
}

interface RawIgdbPlatform {
  id: number;
  name?: string;
  slug?: string;
  platform_family?: {
    name?: string;
    slug?: string;
  };
}

function classifyPlatform(platform: RawIgdbPlatform): PlatformGroupKey | null {
  const slug = (platform.slug ?? "").toLowerCase();
  const name = (platform.name ?? "").toLowerCase();
  const familySlug = (platform.platform_family?.slug ?? "").toLowerCase();
  const familyName = (platform.platform_family?.name ?? "").toLowerCase();

  if (slug === "win" || name === "pc (microsoft windows)") {
    return "pc";
  }
  if (
    familySlug === "playstation" ||
    familyName.includes("playstation") ||
    name.includes("playstation")
  ) {
    return "playstation";
  }
  if (
    familySlug === "xbox" ||
    familyName.includes("xbox") ||
    name.includes("xbox")
  ) {
    return "xbox";
  }
  if (name.includes("nintendo switch") || slug.includes("switch")) {
    return "switch";
  }
  return null;
}

export async function getPlatformGroups(
  adminClient: ReturnType<typeof createServiceClient>,
  creds: { clientId: string; clientSecret: string },
): Promise<Record<PlatformGroupKey, number[]>> {
  const { data } = await adminClient.rpc("_igdb_get_platform_groups");
  const rows = Array.isArray(data) ? data : [];
  const sevenDaysAgo = Date.now() - 7 * 24 * 60 * 60 * 1000;

  const cached: Partial<Record<PlatformGroupKey, number[]>> = {};
  let allFresh = rows.length >= VALID_PLATFORM_GROUPS.length;

  for (const row of rows) {
    const key = row.group_key as PlatformGroupKey;
    const ids = Array.isArray(row.platform_ids)
      ? (row.platform_ids as number[])
      : [];
    const cachedAtMs = Date.parse(String(row.cached_at ?? ""));
    if (
      VALID_PLATFORM_GROUPS.includes(key) &&
      ids.length > 0 &&
      Number.isFinite(cachedAtMs) &&
      cachedAtMs > sevenDaysAgo
    ) {
      cached[key] = ids;
    } else {
      allFresh = false;
    }
  }

  if (
    allFresh &&
    VALID_PLATFORM_GROUPS.every((key) => (cached[key]?.length ?? 0) > 0)
  ) {
    return cached as Record<PlatformGroupKey, number[]>;
  }

  // Obtener los IDs dinámicamente desde el endpoint /v4/platforms de IGDB.
  const rawPlatforms = await igdbPost<RawIgdbPlatform>(
    adminClient,
    creds,
    "platforms",
    "fields id, name, slug, platform_family.name, platform_family.slug; limit 500;",
  );

  const grouped: Record<PlatformGroupKey, number[]> = {
    pc: [],
    playstation: [],
    xbox: [],
    switch: [],
  };

  for (const platform of rawPlatforms) {
    const group = classifyPlatform(platform);
    if (group && typeof platform.id === "number") {
      grouped[group].push(platform.id);
    }
  }

  for (const key of VALID_PLATFORM_GROUPS) {
    const uniqueIds = Array.from(new Set(grouped[key])).sort((a, b) => a - b);
    grouped[key] = uniqueIds;
    await adminClient.rpc("_igdb_save_platform_group", {
      p_group_key: key,
      p_platform_ids: uniqueIds,
    });
  }

  return grouped;
}

export interface RawIgdbGame {
  id: number;
  name?: string;
  summary?: string;
  first_release_date?: number;
  total_rating_count?: number;
  game_type?: number;
  keywords?: Array<{
    id?: number;
    slug?: string;
  }>;
  cover?: {
    image_id?: string;
  };
  platforms?: Array<{
    id?: number;
    name?: string;
    abbreviation?: string;
  }>;
  genres?: Array<{
    name?: string;
  }>;
  involved_companies?: Array<{
    developer?: boolean;
    company?: {
      name?: string;
    };
  }>;
}

const FANGAME_KEYWORD_SLUGS = [
  "fangame",
  "fan-game",
  "fan-made",
  "fan-made-game",
  "fan-remake",
  "fangames",
  "rom-hack",
  "romhack",
  "unofficial-remake",
] as const;

const FANGAME_SLUG_SET = new Set<string>(FANGAME_KEYWORD_SLUGS);

let cachedFangameKeywordIds: number[] | null = null;
let cachedFangameKeywordsAtMs = 0;

export async function getFangameKeywordIds(
  adminClient: ReturnType<typeof createServiceClient>,
  creds: { clientId: string; clientSecret: string },
): Promise<number[]> {
  const twelveHoursMs = 12 * 60 * 60 * 1000;
  if (
    cachedFangameKeywordIds !== null &&
    Date.now() - cachedFangameKeywordsAtMs < twelveHoursMs
  ) {
    return cachedFangameKeywordIds;
  }

  try {
    const slugList = FANGAME_KEYWORD_SLUGS.map((slug) => `"${slug}"`).join(",");
    const rawKeywords = await igdbPost<{ id?: number; slug?: string }>(
      adminClient,
      creds,
      "keywords",
      `fields id, slug; where slug = (${slugList}); limit 50;`,
    );

    const ids = Array.from(
      new Set(
        rawKeywords
          .map((item) => item.id)
          .filter((id): id is number => typeof id === "number"),
      ),
    ).sort((a, b) => a - b);

    cachedFangameKeywordIds = ids;
    cachedFangameKeywordsAtMs = Date.now();
    return ids;
  } catch {
    // Si falla la consulta auxiliar de keywords, no bloquear la busqueda principal.
    return cachedFangameKeywordIds ?? [];
  }
}

export function isLikelyFangame(raw: RawIgdbGame): boolean {
  if (raw.game_type === 12) {
    return true;
  }
  for (const kw of raw.keywords ?? []) {
    const slug = (kw.slug ?? "").toLowerCase().trim();
    if (FANGAME_SLUG_SET.has(slug)) {
      return true;
    }
  }
  return false;
}

export function normalizeIgdbGame(raw: RawIgdbGame): NormalizedGame {
  const coverImageId = raw.cover?.image_id?.trim();
  const coverUrl = coverImageId
    ? `https://images.igdb.com/igdb/image/upload/t_cover_big/${coverImageId}.jpg`
    : null;

  const platformMap = new Map<number, NormalizedPlatform>();
  for (const p of raw.platforms ?? []) {
    if (typeof p.id === "number" && typeof p.name === "string" && p.name) {
      platformMap.set(p.id, {
        id: p.id,
        name: p.name,
        ...(p.abbreviation ? { abbreviation: p.abbreviation } : {}),
      });
    }
  }

  const genres = Array.from(
    new Set(
      (raw.genres ?? [])
        .map((g) => (g.name ?? "").trim())
        .filter((name) => name.length > 0),
    ),
  );

  let developer: string | null = null;
  for (const ic of raw.involved_companies ?? []) {
    const companyName = ic.company?.name?.trim();
    if (ic.developer && companyName) {
      developer = companyName;
      break;
    }
  }

  let releaseDate: string | null = null;
  if (
    typeof raw.first_release_date === "number" &&
    Number.isFinite(raw.first_release_date)
  ) {
    releaseDate = new Date(raw.first_release_date * 1000)
      .toISOString()
      .slice(0, 10);
  }

  return {
    igdb_id: raw.id,
    title: (raw.name ?? "").trim(),
    cover_url: coverUrl,
    summary: (raw.summary ?? "").trim(),
    platforms: Array.from(platformMap.values()),
    genres,
    developer,
    release_date: releaseDate,
    cached_at: new Date().toISOString(),
  };
}

export const IGDB_GAME_FIELDS =
  "id, name, summary, first_release_date, total_rating_count, game_type, keywords.slug, cover.image_id, platforms.id, platforms.name, platforms.abbreviation, genres.name, involved_companies.developer, involved_companies.company.name";
