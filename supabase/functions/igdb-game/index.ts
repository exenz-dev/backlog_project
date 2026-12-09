import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  corsHeaders,
  createServiceClient,
  getIgdbCredentials,
  IGDB_GAME_FIELDS,
  IgdbConfigError,
  igdbPost,
  IgdbUnavailableError,
  jsonResponse,
  normalizeIgdbGame,
  RawIgdbGame,
} from "./igdb.ts";

const CACHE_TTL_MS = 24 * 60 * 60 * 1000;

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

  const rawId = payload.igdbId ?? payload.igdb_id;
  const igdbId = typeof rawId === "number" ? Math.floor(rawId) : Number(rawId);
  const forceRefresh = payload.forceRefresh === true;

  if (!Number.isInteger(igdbId) || igdbId <= 0) {
    return jsonResponse({ error: "invalid_game_id" }, 400);
  }

  const adminClient = createServiceClient();

  const { data: cachedGame } = await adminClient
    .from("games")
    .select(
      "igdb_id, title, cover_url, summary, platforms, genres, developer, release_date, cached_at",
    )
    .eq("igdb_id", igdbId)
    .maybeSingle();

  if (cachedGame && !forceRefresh) {
    const cachedAtMs = Date.parse(String(cachedGame.cached_at ?? ""));
    if (
      Number.isFinite(cachedAtMs) &&
      Date.now() - cachedAtMs < CACHE_TTL_MS
    ) {
      return jsonResponse(
        { game: cachedGame, source: "cache", stale: false },
        200,
      );
    }
  }

  try {
    const creds = getIgdbCredentials();
    const rawGames = await igdbPost<RawIgdbGame>(
      adminClient,
      creds,
      "games",
      `fields ${IGDB_GAME_FIELDS}; where id = ${igdbId}; limit 1;`,
    );

    if (rawGames.length === 0) {
      if (cachedGame) {
        return jsonResponse(
          { game: cachedGame, source: "cache", stale: true },
          200,
        );
      }
      return jsonResponse({ error: "game_not_found" }, 404);
    }

    const normalized = normalizeIgdbGame(rawGames[0]);
    await adminClient
      .from("games")
      .upsert(normalized, { onConflict: "igdb_id" });

    return jsonResponse(
      { game: normalized, source: "igdb", stale: false },
      200,
    );
  } catch (error) {
    if (cachedGame) {
      return jsonResponse(
        { game: cachedGame, source: "cache", stale: true },
        200,
      );
    }
    if (error instanceof IgdbConfigError) {
      return jsonResponse({ error: "igdb_not_configured" }, 503);
    }
    if (error instanceof IgdbUnavailableError) {
      return jsonResponse({ error: "igdb_unavailable" }, 502);
    }
    return jsonResponse({ error: "internal_error" }, 500);
  }
});
