import { activateLicenseForInstallation, getLicenseByKey } from "../_shared/data.ts";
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

    const access = await activateLicenseForInstallation(
      licenseRow,
      installationId,
      String(payload.device_name ?? "This Mac"),
      String(payload.hardware_id ?? payload.device_fingerprint ?? ""),
    );

    return json({ ok: true, access });
  } catch (thrown) {
    const message = thrown instanceof Error ? thrown.message : "Unexpected error.";
    return error(message);
  }
});
