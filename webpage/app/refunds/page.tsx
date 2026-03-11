import { LegalPage } from "@/components/legal-page";
import { siteConfig } from "@/lib/site-config";

export default function RefundsPage() {
  return (
    <LegalPage
      eyebrow="Refund policy"
      title="Refunds for CursorTalk licenses"
      summary="CursorTalk is sold as a one-time license through Paddle as merchant of record. This page describes the refund window and how refunded purchases affect access."
      updatedLabel="Last updated: March 11, 2026"
    >
      <section className="legal-section">
        <h2>1. Refund window</h2>
        <p>
          Customers who purchase CursorTalk through Paddle may request a refund
          within {siteConfig.refundWindowDays} days of the transaction date.
          Paddle processes payments as merchant of record and refund handling is
          aligned with Paddle&apos;s refund policy and applicable consumer rights.
        </p>
      </section>

      <section className="legal-section">
        <h2>2. How to request a refund</h2>
        <p>
          To request a refund, contact{" "}
          <a href={`mailto:${siteConfig.supportEmail}`}>{siteConfig.supportEmail}</a>{" "}
          with your Paddle receipt email or transaction reference, or use the
          support/contact options available through Paddle.
        </p>
      </section>

      <section className="legal-section">
        <h2>3. Effect of a refund</h2>
        <p>
          If a refund is granted, the related license key, activation, or
          entitlement may be deactivated and access to paid features may stop.
        </p>
      </section>

      <section className="legal-section">
        <h2>4. Business information</h2>
        <p>
          CursorTalk is operated under the public business name{" "}
          {siteConfig.publicBusinessName}. The legal business name for this
          product is {siteConfig.businessName}. Public development information
          is available on{" "}
          <a href={siteConfig.githubUrl} target="_blank" rel="noreferrer">
            GitHub
          </a>.
        </p>
      </section>
    </LegalPage>
  );
}
