import { LegalPage } from "@/components/legal-page";
import { siteConfig } from "@/lib/site-config";

export default function RefundsPage() {
  return (
    <LegalPage
      eyebrow="Refund policy"
      title="Refunds for CursorTalk licenses"
      summary="CursorTalk is sold as a one-time license. This page describes when buyers should expect a refund and what happens to the associated license."
      updatedLabel="Last updated: March 11, 2026"
    >
      <section className="legal-section">
        <h2>1. Standard refund window</h2>
        <p>
          Refund requests are generally honored within {siteConfig.refundWindowDays}{" "}
          days of purchase for accidental purchases, duplicate purchases, or
          product issues that prevent normal use and cannot be resolved
          reasonably through support.
        </p>
      </section>

      <section className="legal-section">
        <h2>2. How to request a refund</h2>
        <p>
          Email <a href={`mailto:${siteConfig.supportEmail}`}>{siteConfig.supportEmail}</a>{" "}
          and include the Paddle receipt email or transaction reference. If your
          purchase was made through Paddle, refund processing may be completed
          through Paddle&apos;s billing systems.
        </p>
      </section>

      <section className="legal-section">
        <h2>3. What is not refundable</h2>
        <ul className="policy-list">
          <li>Requests made well after the standard refund window</li>
          <li>Cases involving abusive trial or license circumvention</li>
          <li>Issues caused solely by unsupported environments or user misuse</li>
        </ul>
      </section>

      <section className="legal-section">
        <h2>4. Effect of a refund</h2>
        <p>
          If a refund is granted, the related license key, activation, or
          entitlement may be deactivated and access to paid features may stop.
        </p>
      </section>
    </LegalPage>
  );
}
