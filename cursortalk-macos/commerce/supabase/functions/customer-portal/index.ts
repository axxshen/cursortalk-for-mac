import { getLicenseByInstallation, getLicenseByKey } from "../_shared/data.ts";
import { error, json, readJson } from "../_shared/http.ts";
import { paddleRequest } from "../_shared/paddle.ts";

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

    let licenseRow = null;
    if (licenseKey) {
      licenseRow = await getLicenseByKey(licenseKey);
    }
    if (!licenseRow && installationId) {
      const record = await getLicenseByInstallation(installationId);
      licenseRow = record?.licenseRow ?? null;
    }
    if (!licenseRow?.paddle_customer_id) {
      return error("No billing portal is available for this installation yet.");
    }

    const session = await paddleRequest("POST", `/customers/${licenseRow.paddle_customer_id}/portal-sessions`, {});
    const portalUrl = session?.data?.urls?.general?.overview;
    if (!portalUrl) {
      throw new Error("Paddle did not return a billing portal URL.");
    }
    return json({ ok: true, portal_url: portalUrl });
  } catch (thrown) {
    const message = thrown instanceof Error ? thrown.message : "Unexpected error.";
    return error(message);
  }
});

