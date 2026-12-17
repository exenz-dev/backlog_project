import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function jsonResponse(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}

// Hito 7 (RNF-07): exportacion completa de datos personales del usuario autenticado en JSON.
Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "method_not_allowed" }, 405);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !serviceRoleKey) {
    return jsonResponse({ error: "server_misconfigured" }, 500);
  }

  const authHeader = req.headers.get("Authorization") ?? "";
  const jwt = authHeader.replace(/^Bearer\s+/i, "").trim();
  if (!jwt) {
    return jsonResponse({ error: "unauthenticated" }, 401);
  }

  const adminClient = createClient(supabaseUrl, serviceRoleKey, {
    auth: {
      autoRefreshToken: false,
      persistSession: false,
    },
  });

  const {
    data: { user },
    error: authError,
  } = await adminClient.auth.getUser(jwt);

  if (authError || !user) {
    return jsonResponse({ error: "unauthenticated" }, 401);
  }

  const [
    profileRes,
    listsRes,
    reviewsRes,
    blocksRes,
    feedbackRes,
  ] = await Promise.all([
    adminClient
      .from("profiles")
      .select(
        "id, username, display_name, bio, avatar_url, banner_url, theme, privacy_consent_at, created_at, updated_at",
      )
      .eq("id", user.id)
      .maybeSingle(),
    adminClient
      .from("lists")
      .select(
        "id, name, kind, is_public, position, created_at, updated_at, list_entries(game_id, added_at, position, games(igdb_id, title, developer, release_date))",
      )
      .eq("owner_id", user.id)
      .order("position", { ascending: true }),
    adminClient
      .from("reviews")
      .select(
        "id, game_id, rating, body, has_spoilers, created_at, updated_at, games(igdb_id, title)",
      )
      .eq("user_id", user.id)
      .order("created_at", { ascending: false }),
    adminClient
      .from("blocks")
      .select("blocked_id, blocked_username, blocked_display_name, created_at")
      .eq("blocker_id", user.id)
      .order("created_at", { ascending: false }),
    adminClient
      .from("feedback")
      .select("id, type, description, app_version, os, device, status, created_at")
      .eq("user_id", user.id)
      .order("created_at", { ascending: false }),
  ]);

  if (
    profileRes.error ||
    listsRes.error ||
    reviewsRes.error ||
    blocksRes.error ||
    feedbackRes.error
  ) {
    return jsonResponse({ error: "export_failed" }, 500);
  }

  const exportPayload = {
    schema_version: 1,
    exported_at: new Date().toISOString(),
    account: {
      id: user.id,
      email: user.email ?? null,
      created_at: user.created_at ?? null,
    },
    profile: profileRes.data ?? null,
    lists: listsRes.data ?? [],
    reviews: reviewsRes.data ?? [],
    blocked_users: blocksRes.data ?? [],
    feedback: feedbackRes.data ?? [],
  };

  return jsonResponse({ data: exportPayload }, 200);
});
