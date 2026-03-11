import Link from "next/link";

import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";
import { siteConfig } from "@/lib/site-config";

export default function PricingPage() {
  return (
    <main className="page-shell pricing-page-shell">
      <SiteHeader />

      <section className="pricing-hero">
        <span className="eyebrow">Pricing and purchase details</span>
        <h1>One-time license. Local dictation. No subscription.</h1>
        <p>
          CursorTalk offers a {siteConfig.trialDays}-day free trial and a
          one-time paid license for continued use on a single Mac. Final tax and
          regional pricing are shown inside Paddle Checkout before payment is
          collected.
        </p>
      </section>

      <section className="pricing-grid">
        <article className="pricing-card pricing-card--featured">
          <span className="pricing-kicker">Single purchase</span>
          <h2>{siteConfig.licenseScope} License</h2>
          <p className="pricing-amount">{siteConfig.priceLabel}</p>
          <p className="pricing-description">
            Includes local dictation, on-device transcription, and account-based
            license recovery through Paddle and Supabase.
          </p>
          <ul className="policy-list">
            <li>{siteConfig.trialDays}-day free trial before purchase</li>
            <li>One-time payment, no recurring subscription</li>
            <li>License activates one Mac at a time</li>
            <li>Secure payment handled by Paddle</li>
          </ul>
          <div className="pricing-actions">
            <Link className="primary-button" href="/checkout">
              Open secure checkout page
            </Link>
            <Link className="secondary-button" href="/refunds">
              Review refund policy
            </Link>
          </div>
        </article>

        <article className="pricing-card">
          <span className="pricing-kicker">What happens after purchase</span>
          <h2>License delivery and access</h2>
          <ul className="policy-list">
            <li>
              Paddle confirms payment and sends a transaction webhook to
              CursorTalk&apos;s backend.
            </li>
            <li>A unique license key is generated for the buyer.</li>
            <li>
              The active Mac is linked using installation and hardware IDs to
              prevent abuse of the free trial.
            </li>
            <li>
              CursorTalk refreshes entitlement locally with a 24-hour cached
              access window.
            </li>
          </ul>
        </article>

        <article className="pricing-card">
          <span className="pricing-kicker">Before approval</span>
          <h2>Website review checklist</h2>
          <ul className="policy-list">
            <li>
              Main product site:{" "}
              <code>{siteConfig.siteUrl.replace(/\/$/, "")}/</code>
            </li>
            <li>
              Pricing page:{" "}
              <code>{siteConfig.siteUrl.replace(/\/$/, "")}/pricing</code>
            </li>
            <li>
              Terms of service:{" "}
              <code>{siteConfig.siteUrl.replace(/\/$/, "")}/terms</code>
            </li>
            <li>
              Privacy policy:{" "}
              <code>{siteConfig.siteUrl.replace(/\/$/, "")}/privacy</code>
            </li>
            <li>
              Refund policy:{" "}
              <code>{siteConfig.siteUrl.replace(/\/$/, "")}/refunds</code>
            </li>
          </ul>
        </article>
      </section>

      <SiteFooter />
    </main>
  );
}
