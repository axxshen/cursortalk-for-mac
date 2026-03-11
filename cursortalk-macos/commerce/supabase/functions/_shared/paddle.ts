import { paddleApiBaseUrl, paddleApiKey, paddleNotificationSecret } from "./env.ts";

export async function paddleRequest(method: string, path: string, payload?: unknown) {
  const response = await fetch(`${paddleApiBaseUrl.replace(/\/$/, "")}${path}`, {
    method,
    headers: {
      Authorization: `Bearer ${paddleApiKey}`,
      "Content-Type": "application/json",
      Accept: "application/json",
    },
    body: payload === undefined ? undefined : JSON.stringify(payload),
  });

  const text = await response.text();
  const body = text ? JSON.parse(text) : {};
  if (!response.ok) {
    const errorInfo = body?.error ?? {};
    throw new Error(errorInfo.detail || errorInfo.code || "Paddle API request failed.");
  }
  return body;
}

export async function fetchCustomer(customerId: string) {
  const body = await paddleRequest("GET", `/customers/${customerId}`);
  return body.data ?? {};
}

export async function verifyWebhook(rawBody: string, signatureHeader: string | null) {
  if (!signatureHeader) {
    return false;
  }
  const parts = Object.fromEntries(
    signatureHeader
      .split(";")
      .filter((item) => item.includes("="))
      .map((item) => item.split("=", 2).map((value) => value.trim())),
  );
  const timestamp = parts.ts;
  const signature = parts.h1;
  if (!timestamp || !signature) {
    return false;
  }
  const secretKey = await crypto.subtle.importKey(
    "raw",
    new TextEncoder().encode(paddleNotificationSecret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const signed = await crypto.subtle.sign(
    "HMAC",
    secretKey,
    new TextEncoder().encode(`${timestamp}:${rawBody}`),
  );
  const digest = Array.from(new Uint8Array(signed)).map((value) => value.toString(16).padStart(2, "0")).join("");
  return digest === signature;
}
