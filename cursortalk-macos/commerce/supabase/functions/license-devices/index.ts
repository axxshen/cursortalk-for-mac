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
    if (!licenseKey) {
      return error("license_key is required.");
    }
    const licenseRow = await getLicenseByKey(licenseKey);
    if (!licenseRow) {
      return error("License key not found.");
    }

    const { data, error: queryError } = await supabaseAdmin
      .from("activations")
      .select("id, installation_id, device_name, created_at, last_seen_at")
      .eq("license_id", Number(licenseRow.id))
      .is("deactivated_at", null)
      .order("last_seen_at", { ascending: false });

    if (queryError) {
      throw new Error(queryError.message);
    }

    return json({ ok: true, devices: data ?? [] });
  } catch (thrown) {
    const message = thrown instanceof Error ? thrown.message : "Unexpected error.";
    return error(message);
  }
});

