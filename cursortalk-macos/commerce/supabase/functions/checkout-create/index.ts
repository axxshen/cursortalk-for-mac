import { error, json, readJson } from "../_shared/http.ts";
import { paddleCheckoutUrl, paddlePriceId } from "../_shared/env.ts";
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
    if (!payload.installation_id) {
      return error("installation_id is required.");
    }

    const transaction = await paddleRequest("POST", "/transactions", {
      items: [{ price_id: paddlePriceId, quantity: 1 }],
      collection_mode: "automatic",
      checkout: { url: paddleCheckoutUrl },
      custom_data: {
        installation_id: payload.installation_id,
        device_name: payload.device_name,
        hardware_id: payload.hardware_id,
      },
    });

    const checkoutUrl = transaction?.data?.checkout?.url;
    if (!checkoutUrl) {
      throw new Error("Paddle did not return a checkout URL.");
    }
    return json({ ok: true, checkout_url: checkoutUrl });
  } catch (thrown) {
    const message = thrown instanceof Error ? thrown.message : "Unexpected error.";
    return error(message);
  }
});
