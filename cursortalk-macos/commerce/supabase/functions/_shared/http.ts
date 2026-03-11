export const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type, paddle-signature",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

export function json(payload: unknown, status = 200) {
  return new Response(JSON.stringify(payload), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}

export function error(message: string, status = 400) {
  return json({ ok: false, error: message }, status);
}

export async function readJson(request: Request) {
  const text = await request.text();
  if (!text) {
    return {};
  }
  return JSON.parse(text);
}

