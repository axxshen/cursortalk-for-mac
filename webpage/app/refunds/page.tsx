import { LegalPage } from "@/components/legal-page";
import { siteConfig } from "@/lib/site-config";

export default function RefundsPage() {
  return (
    <LegalPage
      eyebrow="Refund policy"
      title="Refund Policy"
      summary="CursorTalk is offered with a 7-day free trial and a 14-day refund window after purchase."
      updatedLabel="Last updated: March 15, 2026"
    >
      <section className="legal-section">
        <h2>1. Standard refund window</h2>
        <p>
          We offer a 14-day money-back guarantee for first-time purchases of
          CursorTalk licenses.
        </p>
      </section>

      <section className="legal-section">
        <h2>2. Trial before purchase</h2>
        <p>
          Before purchasing, you can try CursorTalk free for 7 days.
        </p>
      </section>

      <section className="legal-section">
        <h2>3. How to request a refund</h2>
        <p>
          If you purchase a license and are not satisfied, you may request a
          refund within 14 days of purchase by contacting{" "}
          <a href={`mailto:${siteConfig.supportEmail}`}>{siteConfig.supportEmail}</a>.
        </p>
      </section>

      <section className="legal-section">
        <h2>4. Additional refund cases</h2>
        <p>
          Refunds may also be provided for duplicate purchases, accidental
          duplicate charges, activation failures, or material technical issues
          that we are unable to resolve.
        </p>
      </section>

      <section className="legal-section">
        <h2>5. After 14 days</h2>
        <p>
          After 14 days, refunds are generally not provided, except where
          required by applicable law.
        </p>
      </section>

      <section className="legal-section">
        <h2>6. Effect of a refund</h2>
        <p>
          If a refund is issued, the associated license key may be revoked and
          access to paid features may be removed.
        </p>
      </section>

      <section className="legal-section">
        <h2>7. Consumer rights and Paddle support</h2>
        <p>
          Nothing in this policy limits any mandatory consumer rights that apply
          in your jurisdiction. Buyers may also contact Paddle order support via{" "}
          <a href="https://paddle.net" target="_blank" rel="noreferrer">
            paddle.net
          </a>{" "}
          for transaction-related assistance.
        </p>
      </section>
    </LegalPage>
  );
}
