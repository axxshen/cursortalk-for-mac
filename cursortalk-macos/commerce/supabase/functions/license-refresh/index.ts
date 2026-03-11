import { activateLicenseForInstallation, buildAccessPayload, getLicenseByInstallation, getLicenseByKey } from "../_shared/data.ts";
import { error, json, readJson } from "../_shared/http.ts";
import { supabaseAdmin } from "../_shared/env.ts";

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return json({ ok: true });
  }
  if (request.method !== "POST") {
    return error("Method not allowed.", 405);
  }

  try {
    const payload = await readJson(request);
    const installationId = String(payload.installation_id ?? "").trim();
    if (installationId) {
      const record = await getLicenseByInstallation(installationId);
      if (record) {
        const { error: updateError } = await supabaseAdmin
          .from("activations")
          .update({ last_seen_at: new Date().toISOString() })
          .eq("id", record.activation.id);
        if (updateError) {
          throw new Error(updateError.message);
        }
        return json({ ok: true, access: await buildAccessPayload(record.licenseRow, record.activation.id) });
      }
    }

    const licenseKey = String(payload.license_key ?? "").trim();
    if (licenseKey && installationId) {
      const licenseRow = await getLicenseByKey(licenseKey);
      if (licenseRow) {
        const access = await activateLicenseForInstallation(
          licenseRow,
          installationId,
          String(payload.device_name ?? "This Mac"),
          String(payload.hardware_id ?? payload.device_fingerprint ?? ""),
        );
        return json({ ok: true, access });
      }
    }

    return json({ ok: true, access: {} });
  } catch (thrown) {
    const message = thrown instanceof Error ? thrown.message : "Unexpected error.";
    return error(message);
  }
});
