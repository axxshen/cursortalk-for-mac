import { supabaseAdmin, trialDays } from "../_shared/env.ts";
import { error, json, readJson } from "../_shared/http.ts";

function nowIso() {
  return new Date().toISOString();
}

function expiresAtIso() {
  return new Date(Date.now() + trialDays * 24 * 3600 * 1000).toISOString();
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return json({ ok: true });
  }
  if (request.method !== "POST") {
    return error("Method not allowed.", 405);
  }

  try {
    const payload = await readJson(request);
    const hardwareId = String(payload.hardware_id ?? "").trim();
    const installationId = String(payload.installation_id ?? "").trim();
    const deviceName = String(payload.device_name ?? "This Mac").trim();

    if (!hardwareId) {
      return error("hardware_id is required.");
    }

    const { data: existing, error: lookupError } = await supabaseAdmin
      .from("trials")
      .select("*")
      .eq("hardware_id", hardwareId)
      .maybeSingle();
    if (lookupError) {
      throw new Error(lookupError.message);
    }

    if (existing) {
      const { data: updated, error: updateError } = await supabaseAdmin
        .from("trials")
        .update({
          installation_id: installationId || existing.installation_id,
          device_name: deviceName || existing.device_name,
          last_seen_at: nowIso(),
        })
        .eq("hardware_id", hardwareId)
        .select("*")
        .single();
      if (updateError) {
        throw new Error(updateError.message);
      }
      return json({
        ok: true,
        trial: {
          hardware_id: updated.hardware_id,
          trial_started_at: updated.trial_started_at,
          trial_expires_at: updated.trial_expires_at,
        },
      });
    }

    const { data: inserted, error: insertError } = await supabaseAdmin
      .from("trials")
      .insert({
        hardware_id: hardwareId,
        installation_id: installationId || null,
        device_name: deviceName || null,
        trial_started_at: nowIso(),
        trial_expires_at: expiresAtIso(),
        last_seen_at: nowIso(),
      })
      .select("*")
      .single();
    if (insertError) {
      throw new Error(insertError.message);
    }

    return json({
      ok: true,
      trial: {
        hardware_id: inserted.hardware_id,
        trial_started_at: inserted.trial_started_at,
        trial_expires_at: inserted.trial_expires_at,
      },
    });
  } catch (thrown) {
    const message = thrown instanceof Error ? thrown.message : "Unexpected error.";
    return error(message, 500);
  }
});
