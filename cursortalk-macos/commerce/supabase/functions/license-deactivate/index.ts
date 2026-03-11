import { getLicenseByKey } from "../_shared/data.ts";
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
    const licenseKey = String(payload.license_key ?? "").trim();
    const installationId = String(payload.installation_id ?? "").trim();
    if (!licenseKey || !installationId) {
      return error("license_key and installation_id are required.");
    }

    const licenseRow = await getLicenseByKey(licenseKey);
    if (!licenseRow) {
      return error("License key not found.");
    }

    const { error: updateError } = await supabaseAdmin
      .from("activations")
      .update({
        deactivated_at: new Date().toISOString(),
        last_seen_at: new Date().toISOString(),
      })
      .eq("license_id", Number(licenseRow.id))
      .eq("installation_id", installationId)
      .is("deactivated_at", null);

    if (updateError) {
      throw new Error(updateError.message);
    }

    return json({ ok: true });
  } catch (thrown) {
    const message = thrown instanceof Error ? thrown.message : "Unexpected error.";
    return error(message);
  }
});

