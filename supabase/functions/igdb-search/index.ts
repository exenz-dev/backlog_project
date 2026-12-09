import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  corsHeaders,
  createServiceClient,
  getFangameKeywordIds,
  getIgdbCredentials,
  getPlatformGroups,
  IGDB_GAME_FIELDS,
  IgdbConfigError,
  igdbPost,
  IgdbUnavailableError,
  isLikelyFangame,
  jsonResponse,
  NormalizedGame,
  normalizeIgdbGame,
  PlatformGroupKey,
  RawIgdbGame,
  VALID_PLATFORM_GROUPS,
} from "./igdb.ts";

function escapeApicalypseString(input: string): string {
  return input.replace(/\\/g, "\\\\").replace(/"/g, '\\"').trim();
}

function relevanceScore(raw: RawIgdbGame, normalizedQuery: string): number {
  const title = (raw.name ?? "").trim().toLowerCase();
  const ratingCount = raw.total_rating_count ?? 0;
  let score = Math.min(ratingCount, 10000);

  if (normalizedQuery.length > 0) {
    if (title === normalizedQuery) {
      score += 100000;
    } else if (title.startsWith(`${normalizedQuery}:`) || title.startsWith(`${normalizedQuery} `)) {
      score += 40000;
    } else if (title.startsWith(normalizedQuery)) {
      score += 30000;
    } else if (title.includes(normalizedQuery)) {
      score += 15000;
    }
  }

  // Priorizar juegos principales (game_type 0) frente a remasters/ports secundarios.
  if (raw.game_type === 0) {
    score += 5000;
  }

  return score;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "method_not_allowed" }, 405);
  }

  let payload: Record<string, unknown>;
  try {
    payload = (await req.json()) as Record<string, unknown>;
  } catch {
    return jsonResponse({ error: "invalid_payload" }, 400);
  }

  const query = typeof payload.query === "string" ? payload.query.trim() : "";
  const rawPlatforms = Array.isArray(payload.platforms)
    ? payload.platforms
    : [];
  const requestedGroups = Array.from(
    new Set(
      rawPlatforms
        .map((item) => String(item).toLowerCase().trim())
        .filter((item): item is PlatformGroupKey =>
          VALID_PLATFORM_GROUPS.includes(item as PlatformGroupKey),
        ),
    ),
  );
  const rawLimit = typeof payload.limit === "number" ? payload.limit : 20;
  const limit = Math.max(1, Math.min(30, Math.floor(rawLimit)));
  const rawOffset = typeof payload.offset === "number" ? payload.offset : 0;
  const offset = Math.max(0, Math.floor(rawOffset));
  const includeDlcs =
    typeof payload.includeDlcs === "boolean" ? payload.includeDlcs : true;
  const includeMods =
    typeof payload.includeMods === "boolean" ? payload.includeMods : false;
  const includeFangames =
    typeof payload.includeFangames === "boolean"
      ? payload.includeFangames
      : false;

  if (query.length === 0 && requestedGroups.length === 0) {
    return jsonResponse(
      { games: [], hasMore: false, offset: 0, source: "empty" },
      200,
    );
  }

  const adminClient = createServiceClient();

  try {
    const creds = getIgdbCredentials();
    const platformGroups = await getPlatformGroups(adminClient, creds);

    const allowedPlatformIds = Array.from(
      new Set(requestedGroups.flatMap((group) => platformGroups[group] ?? [])),
    );

    // Tipos oficiales base: juego principal (0), remake (8), remaster (9), edicion ampliada (10) y port (11).
    const allowedGameTypes: number[] = [0, 8, 9, 10, 11];
    if (includeDlcs) {
      // DLC (1), expansion (2) y expansion independiente (4).
      allowedGameTypes.push(1, 2, 4);
    }
    if (includeMods) {
      // Mod (5).
      allowedGameTypes.push(5);
    }
    if (includeFangames) {
      // Fork (12) suele agrupar proyectos derivados/fan-made en IGDB.
      allowedGameTypes.push(12);
    }

    const whereClauses: string[] = [
      "version_parent = null",
      `(game_type = (${allowedGameTypes.join(",")}) | game_type = null)`,
    ];
    if (!includeFangames) {
      const fangameKeywordIds = await getFangameKeywordIds(adminClient, creds);
      if (fangameKeywordIds.length > 0) {
        whereClauses.push(
          `(keywords = null | keywords != (${fangameKeywordIds.join(",")}))`,
        );
      }
    }
    if (allowedPlatformIds.length > 0) {
      whereClauses.push(`platforms = (${allowedPlatformIds.join(",")})`);
    }

    const lines: string[] = [`fields ${IGDB_GAME_FIELDS};`];
    if (query.length > 0) {
      lines.push(`search "${escapeApicalypseString(query)}";`);
    } else {
      lines.push("sort total_rating_count desc;");
      whereClauses.push("total_rating_count != null");
    }
    lines.push(`where ${whereClauses.join(" & ")};`);
    // Pedir 1 extra para detectar si hay mas paginas.
    lines.push(`limit ${limit + 1};`);
    if (offset > 0) {
      lines.push(`offset ${offset};`);
    }

    const rawGames = await igdbPost<RawIgdbGame>(
      adminClient,
      creds,
      "games",
      lines.join(" "),
    );

    const hasMore = rawGames.length > limit;
    const rawPage = hasMore ? rawGames.slice(0, limit) : rawGames;
    const pageRaw = includeFangames
      ? rawPage
      : rawPage.filter((raw) => !isLikelyFangame(raw));

    // En la primera pagina con texto, mejorar relevancia priorizando coincidencia exacta y juego principal.
    const orderedRaw =
      query.length > 0 && offset === 0
        ? [...pageRaw].sort(
            (a, b) =>
              relevanceScore(b, query.toLowerCase()) -
              relevanceScore(a, query.toLowerCase()),
          )
        : pageRaw;

    // Garantizar RF-18: deduplicacion estricta por igdb_id.
    const uniqueById = new Map<number, NormalizedGame>();
    for (const raw of orderedRaw) {
      if (typeof raw.id !== "number" || uniqueById.has(raw.id)) {
        continue;
      }
      const normalized = normalizeIgdbGame(raw);
      if (normalized.title.length > 0) {
        uniqueById.set(normalized.igdb_id, normalized);
      }
    }

    const games = Array.from(uniqueById.values());

    if (games.length > 0) {
      await adminClient
        .from("games")
        .upsert(games, { onConflict: "igdb_id" });
    }

    return jsonResponse(
      { games, hasMore, offset, source: "igdb", stale: false },
      200,
    );
  } catch (error) {
    if (error instanceof IgdbConfigError) {
      return jsonResponse({ error: "igdb_not_configured" }, 503);
    }

    if (error instanceof IgdbUnavailableError) {
      if (query.length > 0) {
        const safePattern = query.replace(/[%_]/g, "\\$&");
        const { data: cachedGames } = await adminClient
          .from("games")
          .select(
            "igdb_id, title, cover_url, summary, platforms, genres, developer, release_date, cached_at",
          )
          .ilike("title", `%${safePattern}%`)
          .range(offset, offset + limit - 1);

        if (cachedGames && cachedGames.length > 0) {
          return jsonResponse(
            {
              games: cachedGames,
              hasMore: cachedGames.length >= limit,
              offset,
              source: "cache",
              stale: true,
            },
            200,
          );
        }
      }
      return jsonResponse({ error: "igdb_unavailable" }, 502);
    }

    return jsonResponse({ error: "internal_error" }, 500);
  }
});
