"use client";

import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { useEffect, useMemo, useRef, useState } from "react";

import { siteConfig } from "@/lib/site-config";

declare global {
  interface Window {
    Paddle?: {
      Environment?: {
        set: (environment: string) => void;
      };
      Checkout?: {
        open: (options: {
          transactionId: string;
          settings?: {
            displayMode?: string;
            theme?: string;
          };
        }) => void;
      };
      Initialize: (options: {
        token: string;
        checkout?: {
          settings?: {
            displayMode?: string;
            theme?: string;
          };
        };
      }) => void;
    };
  }
}

const paddleClientToken = process.env.NEXT_PUBLIC_PADDLE_CLIENT_TOKEN ?? "";
const licensingApiBaseUrl =
  process.env.NEXT_PUBLIC_LICENSING_API_BASE_URL ?? "";

function resolvePaddleEnvironment(token: string) {
  const configured = process.env.NEXT_PUBLIC_PADDLE_ENVIRONMENT?.trim();
  if (configured) {
    return configured;
  }

  return token.startsWith("test_") ? "sandbox" : "production";
}

const paddleEnvironment = resolvePaddleEnvironment(paddleClientToken);

function loadPaddleJs() {
  if (typeof window === "undefined") {
    return Promise.resolve();
  }

  if (window.Paddle) {
    return Promise.resolve();
  }

  return new Promise<void>((resolve, reject) => {
    const existing = document.querySelector<HTMLScriptElement>(
      'script[data-paddle-js="true"]',
    );
    if (existing) {
      existing.addEventListener("load", () => resolve(), { once: true });
      existing.addEventListener(
        "error",
        () => reject(new Error("Failed to load Paddle.js.")),
        { once: true },
      );
      return;
    }

    const script = document.createElement("script");
    script.src = "https://cdn.paddle.com/paddle/v2/paddle.js";
    script.async = true;
    script.dataset.paddleJs = "true";
    script.onload = () => resolve();
    script.onerror = () => reject(new Error("Failed to load Paddle.js."));
    document.head.appendChild(script);
  });
}

export function CheckoutLauncher() {
  const searchParams = useSearchParams();
  const transactionId = useMemo(
    () =>
      searchParams.get("_ptxn")?.trim() ??
      searchParams.get("transaction_id")?.trim() ??
      "",
    [searchParams],
  );
  const initializedRef = useRef(false);
  const openedTransactionRef = useRef<string | null>(null);
  const pollTimerRef = useRef<number | null>(null);
  const [status, setStatus] = useState("Preparing secure checkout…");
  const [detail, setDetail] = useState(
    "If you opened this page from CursorTalk or a Paddle payment link, checkout will launch automatically.",
  );
  const [licenseKey, setLicenseKey] = useState("");
  const [copyLabel, setCopyLabel] = useState("Copy key");

  useEffect(() => {
    let cancelled = false;

    async function initializeCheckout() {
      if (!paddleClientToken) {
        setStatus("Checkout is not configured yet.");
        setDetail(
          "Set NEXT_PUBLIC_PADDLE_CLIENT_TOKEN before using this page as your Paddle payment link.",
        );
        return;
      }

      try {
        await loadPaddleJs();
        if (cancelled) {
          return;
        }

        if (!initializedRef.current) {
          window.Paddle?.Environment?.set(paddleEnvironment);
          window.Paddle?.Initialize({
            token: paddleClientToken,
            checkout: {
              settings: {
                displayMode: "overlay",
                theme: "light",
              },
            },
          });
          initializedRef.current = true;
        }

        if (!transactionId) {
          setStatus("Secure checkout page is ready.");
          setDetail(
            "Use this URL as the approved Paddle payment page. Paddle will append a transaction ID automatically when it sends buyers here.",
          );
          return;
        }

        if (openedTransactionRef.current !== transactionId) {
          window.Paddle?.Checkout?.open({
            transactionId,
            settings: {
              displayMode: "overlay",
              theme: "light",
            },
          });
          openedTransactionRef.current = transactionId;
        }

        setStatus("Secure checkout launched.");
        setDetail(
          "Finish payment in the Paddle overlay. This page will keep checking for your CursorTalk license key automatically.",
        );
      } catch (error) {
        if (cancelled) {
          return;
        }

        setStatus("Could not load Paddle checkout.");
        setDetail(
          error instanceof Error
            ? error.message
            : "Unexpected checkout setup error.",
        );
      }
    }

    void initializeCheckout();

    return () => {
      cancelled = true;
    };
  }, [transactionId]);

  useEffect(() => {
    if (!transactionId || !licensingApiBaseUrl) {
      return;
    }

    let cancelled = false;

    async function lookupLicense() {
      try {
        const response = await fetch(
          `${licensingApiBaseUrl.replace(/\/$/, "")}/license-lookup`,
          {
            method: "POST",
            headers: {
              "Content-Type": "application/json",
            },
            body: JSON.stringify({ transaction_id: transactionId }),
          },
        );
        const payload = (await response.json()) as {
          ok?: boolean;
          ready?: boolean;
          license_key?: string;
        };

        if (cancelled || !payload.ok) {
          return;
        }

        if (!payload.ready || !payload.license_key) {
          setStatus(
            "Payment received. Waiting for CursorTalk to generate your license key…",
          );
          setDetail("This usually takes a few seconds after payment clears.");
          return;
        }

        setLicenseKey(payload.license_key);
        setStatus("Payment complete. Your license key is ready.");
        setDetail(
          "Return to CursorTalk to finish unlocking this Mac. If auto-unlock does not happen, paste the key manually in the app.",
        );
        if (pollTimerRef.current !== null) {
          window.clearInterval(pollTimerRef.current);
          pollTimerRef.current = null;
        }
      } catch {
        if (!cancelled) {
          setStatus("Checkout finished, but license lookup is still pending.");
          setDetail("Please wait a moment and refresh this page if needed.");
        }
      }
    }

    pollTimerRef.current = window.setInterval(() => {
      void lookupLicense();
    }, 2500);
    void lookupLicense();

    return () => {
      cancelled = true;
      if (pollTimerRef.current !== null) {
        window.clearInterval(pollTimerRef.current);
        pollTimerRef.current = null;
      }
    };
  }, [transactionId]);

  async function copyLicenseKey() {
    if (!licenseKey) {
      return;
    }

    await navigator.clipboard.writeText(licenseKey);
    setCopyLabel("Copied");
    window.setTimeout(() => {
      setCopyLabel("Copy key");
    }, 2000);
  }

  return (
    <div className="checkout-card">
      <div className="checkout-copy">
        <span className="eyebrow">Approved payment page</span>
        <h1>CursorTalk secure checkout</h1>
        <p>
          This page is designed for Paddle website approval and hosted payment
          links. It loads Paddle.js on the approved domain and hands license
          provisioning off to CursorTalk&apos;s backend after payment.
        </p>
      </div>

      <div className="checkout-panel">
        <p className="checkout-status">{status}</p>
        <p className="checkout-detail">{detail}</p>
        <div className="checkout-meta">
          <span>Website: {siteConfig.siteUrl}</span>
          <span>Pricing page: /pricing</span>
          <span>Policies: /terms, /privacy, /refunds</span>
        </div>

        {licenseKey ? (
          <div className="checkout-license-box">
            <p className="checkout-license-label">Your license key is ready</p>
            <p className="checkout-license-key">{licenseKey}</p>
            <button type="button" className="primary-button" onClick={copyLicenseKey}>
              {copyLabel}
            </button>
          </div>
        ) : null}

        {!transactionId ? (
          <div className="checkout-note">
            <p>
              If you are reviewing the site, this page is intentionally safe to
              open without a live Paddle transaction. When Paddle redirects a
              buyer here, it appends the transaction ID automatically.
            </p>
            <p>
              For product details, pricing context, and legal links, visit{" "}
              <Link href="/pricing">the pricing page</Link>.
            </p>
          </div>
        ) : null}
      </div>
    </div>
  );
}
