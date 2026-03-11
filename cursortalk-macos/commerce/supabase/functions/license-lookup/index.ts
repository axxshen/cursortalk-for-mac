import { supabaseAdmin } from "../_shared/env.ts";
import { error, json, readJson } from "../_shared/http.ts";

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return json({ ok: true });
  }
  if (request.method !== "POST") {
    return error("Method not allowed.", 405);
  }

  try {
    const payload = await readJson(request);
    const transactionId = String(payload.transaction_id ?? "").trim();
    if (!transactionId) {
      return error("transaction_id is required.");
    }

    const { data: licenseRow, error: lookupError } = await supabaseAdmin
      .from("licenses")
      .select("license_key, customer_email, created_at")
      .eq("paddle_transaction_id", transactionId)
      .maybeSingle();
    if (lookupError) {
      throw new Error(lookupError.message);
    }
    if (!licenseRow) {
      return json({ ok: true, ready: false });
    }

    return json({
      ok: true,
      ready: true,
      license_key: licenseRow.license_key,
      customer_email: licenseRow.customer_email,
      created_at: licenseRow.created_at,
    });
  } catch (thrown) {
    const message = thrown instanceof Error ? thrown.message : "Unexpected error.";
    return error(message, 500);
  }
});
