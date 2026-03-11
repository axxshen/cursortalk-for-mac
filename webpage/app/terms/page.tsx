import Link from "next/link";

import { LegalPage } from "@/components/legal-page";
import { siteConfig } from "@/lib/site-config";

export default function TermsPage() {
  return (
    <LegalPage
      eyebrow="Terms of service"
      title="Terms for using CursorTalk"
      summary="These terms govern use of the CursorTalk website, native macOS app, trial, checkout flow, and one-time license."
      updatedLabel="Last updated: March 11, 2026"
    >
      <section className="legal-section">
        <h2>1. Operator information</h2>
        <p>
          CursorTalk is the trading name used for this product. It is operated
          under the public business name {siteConfig.publicBusinessName}. The
          legal business name operating CursorTalk is {siteConfig.businessName}.
          Public development information is available on{" "}
          <a href={siteConfig.githubUrl} target="_blank" rel="noreferrer">
            GitHub
          </a>.
        </p>
      </section>

      <section className="legal-section">
        <h2>2. Agreement</h2>
        <p>
          By accessing the CursorTalk website, downloading the app, starting a
          free trial, or purchasing a license, you agree to these terms.
          CursorTalk may update these terms as the product and checkout flow
          evolve.
        </p>
      </section>

      <section className="legal-section">
        <h2>3. License scope</h2>
        <p>
          CursorTalk currently offers a {siteConfig.trialDays}-day free trial
          and a one-time {siteConfig.licenseScope.toLowerCase()} license. A
          valid purchase unlocks use of CursorTalk on the number of devices
          shown at checkout and in the app. Resale, unauthorized sharing, and
          attempts to bypass device limits are not permitted.
        </p>
      </section>

      <section className="legal-section">
        <h2>4. Payments and billing</h2>
        <p>
          Payments are processed by Paddle, which acts as merchant of record.
          Taxes, local currency conversion, and final totals are shown during
          checkout before payment is collected. License delivery depends on a
          successful payment confirmation and backend provisioning flow.
        </p>
      </section>

      <section className="legal-section">
        <h2>5. Trial and anti-abuse controls</h2>
        <p>
          To run the free trial and enforce one-time licensing fairly,
          CursorTalk may store installation identifiers, hardware identifiers,
          device names, license activations, and entitlement refresh metadata.
          Attempts to evade trial or activation limits may result in access
          being limited or revoked.
        </p>
      </section>

      <section className="legal-section">
        <h2>6. Acceptable use</h2>
        <p>
          You may not use CursorTalk to violate applicable law, infringe others&apos;
          rights, reverse engineer the service provisioning flow, or interfere
          with Paddle, Supabase, or the product&apos;s licensing systems.
        </p>
      </section>

      <section className="legal-section">
        <h2>7. Availability and changes</h2>
        <p>
          CursorTalk is provided on an ongoing basis, but features, supported
          languages, trial rules, and license behavior may change over time. We
          may suspend or limit access if necessary for fraud prevention, abuse
          control, maintenance, or legal compliance.
        </p>
      </section>

      <section className="legal-section">
        <h2>8. Refunds</h2>
        <p>
          Refunds are handled under the published{" "}
          <Link href="/refunds">refund policy</Link>. If a refund is granted,
          the related license key or activation may be deactivated.
        </p>
      </section>

      <section className="legal-section">
        <h2>9. Warranty and liability</h2>
        <p>
          CursorTalk is provided on an “as is” and “as available” basis to the
          maximum extent permitted by law. To that same extent, liability is
          limited to the amount paid for the applicable license.
        </p>
      </section>

      <section className="legal-section">
        <h2>10. Contact</h2>
        <p>
          For legal notices, billing questions, or support requests regarding
          {siteConfig.businessName}, contact{" "}
          <a href={`mailto:${siteConfig.supportEmail}`}>{siteConfig.supportEmail}</a>.
        </p>
      </section>
    </LegalPage>
  );
}
