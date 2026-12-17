import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const DAILY_LIMIT = 5;
const MAX_DESCRIPTION_LENGTH = 2000;
const MAX_META_LENGTH = 120;

function jsonResponse(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}

function sanitizeMeta(value: unknown): string {
  if (typeof value !== "string") {
    return "";
  }
  return value.trim().slice(0, MAX_META_LENGTH);
}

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

  let payload: Record<string, unknown>;
  try {
    payload = (await req.json()) as Record<string, unknown>;
  } catch {
    return jsonResponse({ error: "invalid_payload" }, 400);
  }

  const rawType = typeof payload.type === "string"
    ? payload.type.trim().toLowerCase()
    : "";
  if (rawType !== "bug" && rawType !== "suggestion") {
    return jsonResponse({ error: "invalid_type" }, 400);
  }

  const description = typeof payload.description === "string"
    ? payload.description.trim()
    : "";
  if (description.length === 0 || description.length > MAX_DESCRIPTION_LENGTH) {
    return jsonResponse({ error: "invalid_description" }, 400);
  }

  const appVersion = sanitizeMeta(payload.appVersion);
  const os = sanitizeMeta(payload.os);
  const device = sanitizeMeta(payload.device);

  // Secretos exclusivamente en servidor (RF-24): nunca se devuelven al cliente.
  const resendApiKey = (Deno.env.get("RESEND_API_KEY") ?? "").trim();
  const feedbackEmail = (Deno.env.get("FEEDBACK_EMAIL") ?? "").trim();
  if (!resendApiKey || !feedbackEmail) {
    return jsonResponse({ error: "feedback_not_configured" }, 503);
  }

  // Limite de 5 envios en las ultimas 24 horas por usuario.
  const sinceIso = new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString();
  const { count, error: countError } = await adminClient
    .from("feedback")
    .select("id", { count: "exact", head: true })
    .eq("user_id", user.id)
    .gte("created_at", sinceIso);

  if (countError) {
    return jsonResponse({ error: "internal_error" }, 500);
  }

  if ((count ?? 0) >= DAILY_LIMIT) {
    return jsonResponse({ error: "daily_limit_reached" }, 429);
  }

  // Obtener @nombre del remitente para dar contexto en el correo.
  const { data: profileRow } = await adminClient
    .from("profiles")
    .select("username")
    .eq("id", user.id)
    .maybeSingle();
  const username =
    typeof profileRow?.username === "string" && profileRow.username.length > 0
      ? `@${profileRow.username}`
      : user.id;

  const { data: inserted, error: insertError } = await adminClient
    .from("feedback")
    .insert({
      user_id: user.id,
      type: rawType,
      description,
      app_version: appVersion,
      os,
      device,
      status: "new",
    })
    .select("id, created_at")
    .single();

  if (insertError || !inserted) {
    return jsonResponse({ error: "internal_error" }, 500);
  }

  const typeLabel = rawType === "bug" ? "Bug" : "Sugerencia";
  const emailBody = [
    `Nuevo feedback en Backlog Project`,
    ``,
    `Tipo: ${typeLabel}`,
    `Usuario: ${username} (${user.id})`,
    `Fecha (UTC): ${inserted.created_at}`,
    `ID de registro: ${inserted.id}`,
    ``,
    `Descripción:`,
    description,
    ``,
    `Datos técnicos adjuntos:`,
    `- Versión de la app: ${appVersion || "No disponible"}`,
    `- Sistema operativo: ${os || "No disponible"}`,
    `- Dispositivo: ${device || "No disponible"}`,
  ].join("\n");

  let resendResp: Response;
  try {
    resendResp = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${resendApiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        from: "Backlog Project <onboarding@resend.dev>",
        to: [feedbackEmail],
        subject: `[Backlog Project] ${typeLabel} de ${username}`,
        text: emailBody,
      }),
    });
  } catch {
    return jsonResponse({ error: "email_delivery_failed" }, 502);
  }

  if (!resendResp.ok) {
    return jsonResponse({ error: "email_delivery_failed" }, 502);
  }

  return jsonResponse({ ok: true, id: inserted.id }, 200);
});
