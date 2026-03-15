import { createClient } from "npm:@supabase/supabase-js@2";

function requireEnv(name: string) {
  const value = Deno.env.get(name);
  if (!value) {
    throw new Error(`${name} is not configured.`);
  }
  return value;
}

export const supabaseUrl = requireEnv("SUPABASE_URL");
export const supabaseServiceRoleKey = requireEnv("SUPABASE_SERVICE_ROLE_KEY");
export const supabaseAdmin = createClient(supabaseUrl, supabaseServiceRoleKey, {
  auth: { persistSession: false, autoRefreshToken: false },
});

export const paddleApiKey = requireEnv("PADDLE_API_KEY");
export const paddleNotificationSecret = requireEnv("PADDLE_NOTIFICATION_SECRET");
export const paddlePriceId = requireEnv("PADDLE_PRICE_ID");

function resolvePaddleApiBaseUrl() {
  const configured = Deno.env.get("PADDLE_API_BASE_URL");
  if (configured) {
    return configured;
  }

  return paddleApiKey.startsWith("pdl_sdbx_")
    ? "https://sandbox-api.paddle.com"
    : "https://api.paddle.com";
}

export const paddleApiBaseUrl = resolvePaddleApiBaseUrl();
export const paddleCheckoutUrl = requireEnv("PADDLE_CHECKOUT_URL");
export const licenseMaxActivations = Number(Deno.env.get("CURSORTALK_MAX_ACTIVATIONS") ?? "1");
export const licenseCacheHours = Number(Deno.env.get("CURSORTALK_LICENSE_CACHE_HOURS") ?? "24");
export const trialDays = Number(Deno.env.get("CURSORTALK_TRIAL_DAYS") ?? "7");
