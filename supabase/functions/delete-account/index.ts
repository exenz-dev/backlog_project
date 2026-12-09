import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const REQUIRED_CONFIRMATION = "ELIMINAR MI CUENTA";

function jsonResponse(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}

async function deleteUserBucketFolder(
  adminClient: ReturnType<typeof createClient>,
  bucket: string,
  userId: string,
): Promise<boolean> {
  const { data: files, error: listError } = await adminClient.storage
    .from(bucket)
    .list(userId, { limit: 100 });

  if (listError) {
    return false;
  }

  if (!files || files.length === 0) {
    return true;
  }

  const paths = files
    .filter((item) => item.name)
    .map((item) => `${userId}/${item.name}`);

  if (paths.length === 0) {
    return true;
  }

  const { error: removeError } = await adminClient.storage
    .from(bucket)
    .remove(paths);

  return !removeError;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "method_not_allowed" }, 405);
  }

  const authHeader = req.headers.get("Authorization");
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return jsonResponse({ error: "unauthorized" }, 401);
  }

  let payload: Record<string, unknown>;
  try {
    payload = (await req.json()) as Record<string, unknown>;
  } catch {
    return jsonResponse({ error: "invalid_payload" }, 400);
  }

  const password = typeof payload.password === "string" ? payload.password : "";
  const confirmation =
    typeof payload.confirmation === "string" ? payload.confirmation.trim() : "";

  if (!password) {
    return jsonResponse({ error: "password_required" }, 400);
  }

  if (confirmation !== REQUIRED_CONFIRMATION) {
    return jsonResponse({ error: "confirmation_mismatch" }, 400);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const supabaseServiceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

  if (!supabaseUrl || !supabaseAnonKey || !supabaseServiceRoleKey) {
    return jsonResponse({ error: "server_misconfigured" }, 500);
  }

  const userClient = createClient(supabaseUrl, supabaseAnonKey, {
    global: {
      headers: { Authorization: authHeader },
    },
    auth: {
      autoRefreshToken: false,
      persistSession: false,
    },
  });

  const {
    data: { user },
    error: userError,
  } = await userClient.auth.getUser();

  if (userError || !user || !user.email) {
    return jsonResponse({ error: "unauthorized" }, 401);
  }

  // Verificar la contraseña del usuario antes de eliminar su cuenta.
  const verifyClient = createClient(supabaseUrl, supabaseAnonKey, {
    auth: {
      autoRefreshToken: false,
      persistSession: false,
    },
  });

  const { data: verifyData, error: verifyError } =
    await verifyClient.auth.signInWithPassword({
      email: user.email,
      password,
    });

  if (verifyError || !verifyData.user || verifyData.user.id !== user.id) {
    return jsonResponse({ error: "invalid_password" }, 403);
  }

  const adminClient = createClient(supabaseUrl, supabaseServiceRoleKey, {
    auth: {
      autoRefreshToken: false,
      persistSession: false,
    },
  });

  // 1. Borrar fotos de perfil y banners del usuario en Storage.
  const avatarsDeleted = await deleteUserBucketFolder(
    adminClient,
    "avatars",
    user.id,
  );
  if (!avatarsDeleted) {
    return jsonResponse({ error: "storage_delete_failed" }, 500);
  }

  const bannersDeleted = await deleteUserBucketFolder(
    adminClient,
    "banners",
    user.id,
  );
  if (!bannersDeleted) {
    return jsonResponse({ error: "storage_delete_failed" }, 500);
  }

  // 2. Eliminar cuenta de auth.users (borra en cascada profiles y datos ligados).
  const { error: deleteError } = await adminClient.auth.admin.deleteUser(
    user.id,
  );

  if (deleteError) {
    return jsonResponse({ error: "account_delete_failed" }, 500);
  }

  return jsonResponse({ deleted: true }, 200);
});
