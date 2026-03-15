import { activateLicenseForInstallation } from "../_shared/data.ts";
import { licenseMaxActivations, supabaseAdmin } from "../_shared/env.ts";
import { error, json } from "../_shared/http.ts";
import { canonicalEmail, generateLicenseKey } from "../_shared/license.ts";
import { fetchCustomer, verifyWebhook } from "../_shared/paddle.ts";

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return json({ ok: true });
  }
  if (request.method !== "POST") {
    return error("Method not allowed.", 405);
  }

  try {
    const rawBody = await request.text();
    const isValid = await verifyWebhook(rawBody, request.headers.get("Paddle-Signature"));
    if (!isValid) {
      return error("Invalid Paddle webhook signature.", 401);
    }

    const payload = JSON.parse(rawBody);
    const eventId = String(payload.event_id ?? "");
    const eventType = String(payload.event_type ?? "");
    if (!eventId || !eventType) {
      return error("Invalid Paddle webhook payload.");
    }

    const { data: existingEvent, error: eventLookupError } = await supabaseAdmin
      .from("webhook_events")
      .select("event_id")
      .eq("event_id", eventId)
      .maybeSingle();
    if (eventLookupError) {
      throw new Error(eventLookupError.message);
    }
    if (existingEvent) {
      return json({ ok: true, deduplicated: true });
    }

    if (eventType === "transaction.completed" || eventType === "transaction.paid") {
      await processTransactionCompleted(payload.data ?? {});
    }

    const { error: insertEventError } = await supabaseAdmin.from("webhook_events").insert({
      event_id: eventId,
      event_type: eventType,
      processed_at: new Date().toISOString(),
    });
    if (insertEventError) {
      throw new Error(insertEventError.message);
    }

    return json({ ok: true });
  } catch (thrown) {
    const message = thrown instanceof Error ? thrown.message : "Unexpected error.";
    return error(message, 500);
  }
});

async function processTransactionCompleted(data: Record<string, unknown>) {
  const transactionId = String(data.id ?? "");
  if (!transactionId) {
    return;
  }

  const customData = (data.custom_data ?? {}) as Record<string, unknown>;
  const installationId = String(customData.installation_id ?? "");
  const deviceName = String(customData.device_name ?? "This Mac");
  const hardwareId = String(customData.hardware_id ?? customData.device_fingerprint ?? "");
  const customerId = String(data.customer_id ?? ((data.customer as Record<string, unknown> | undefined)?.id ?? ""));
  let customerEmail = canonicalEmail(String((data.customer as Record<string, unknown> | undefined)?.email ?? ""));

  if (customerId && !customerEmail) {
    const customer = await fetchCustomer(customerId);
    customerEmail = canonicalEmail(customer.email);
  }

  const { data: existingLicense, error: licenseLookupError } = await supabaseAdmin
    .from("licenses")
    .select("*")
    .eq("paddle_transaction_id", transactionId)
    .maybeSingle();
  if (licenseLookupError) {
    throw new Error(licenseLookupError.message);
  }

  let licenseRow = existingLicense;
  if (!licenseRow) {
    const { data: inserted, error: insertError } = await supabaseAdmin
      .from("licenses")
      .insert({
        license_key: generateLicenseKey(),
        paddle_transaction_id: transactionId,
        paddle_customer_id: customerId || null,
        customer_email: customerEmail,
        status: "active",
        max_activations: licenseMaxActivations,
        created_at: new Date().toISOString(),
        updated_at: new Date().toISOString(),
      })
      .select("*")
      .single();
    if (insertError) {
      throw new Error(insertError.message);
    }
    licenseRow = inserted;
  } else {
    const { data: updated, error: updateError } = await supabaseAdmin
      .from("licenses")
      .update({
        paddle_customer_id: customerId || licenseRow.paddle_customer_id,
        customer_email: customerEmail ?? licenseRow.customer_email,
        status: "active",
        updated_at: new Date().toISOString(),
      })
      .eq("id", licenseRow.id)
      .select("*")
      .single();
    if (updateError) {
      throw new Error(updateError.message);
    }
    licenseRow = updated;
  }

  if (installationId && licenseRow) {
    try {
      await activateLicenseForInstallation(licenseRow, installationId, deviceName, hardwareId);
    } catch {
      return;
    }
  }
}
