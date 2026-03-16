import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";
import { siteConfig } from "@/lib/site-config";

const reasonsToBuyNow = [
  {
    title: "Launch pricing",
    body: "Get in early at the lowest public price.",
  },
  {
    title: "No subscription",
    body: "Pay once and keep your license on one Mac.",
  },
  {
    title: "Private by default",
    body: "CursorTalk runs on-device, not in a browser tab.",
  },
];

const includedItems = [
  "Native macOS menu bar app",
  "Offline dictation",
  "Local transcription",
  "License recovery",
  "Secure payment with Paddle",
];

const faqItems = [
  {
    question: "Can I try before buying?",
    answer: `Yes. CursorTalk includes a ${siteConfig.trialDays}-day free trial.`,
  },
  {
    question: "Is this a subscription?",
    answer: "No. This is a one-time purchase for one Mac.",
  },
  {
    question: "Can I get a refund?",
    answer: `Yes. There is a ${siteConfig.refundWindowDays}-day refund window after purchase.`,
  },
  {
    question: "Why buy now?",
    answer: "This is an early bird launch price and it will increase later.",
  },
];

export default function PricingPage() {
  return (
    <main className="page-shell pricing-page-shell">
      <SiteHeader />

      <section className="pricing-hero">
        <span className="eyebrow">Early Bird</span>
        <h1>Early Bird Lifetime License</h1>
        <p>
          Try CursorTalk free for {siteConfig.trialDays} days. If you love it,
          unlock one Mac for {siteConfig.priceLabel}. No subscription.{" "}
          {siteConfig.refundWindowDays}-day money-back guarantee.
        </p>
        <div className="pricing-actions pricing-actions--center">
          <a
            className="primary-button"
            href={siteConfig.downloadUrl}
            target="_blank"
            rel="noreferrer"
          >
            Download for macOS
          </a>
        </div>
        <br/>
        <p className="pricing-note">
          {siteConfig.trialDays}-day free trial • {siteConfig.priceLabel} one-time •{" "}
          {siteConfig.refundWindowDays}-day refund
        </p>
      </section>

      <section className="pricing-grid pricing-grid--single">
        <article className="pricing-card pricing-card--featured pricing-card--focus">
          <h2>{siteConfig.licenseScope} Lifetime License</h2>
          <p className="pricing-amount">{siteConfig.priceLabel}</p>
          <p className="pricing-description">
            Pay once. Keep it on one Mac.
          </p>
          <div className="pricing-feature-grid">
            {includedItems.map((item) => (
              <div className="pricing-feature-pill" key={item}>
                {item}
              </div>
            ))}
            <div className="pricing-feature-pill">
              {siteConfig.trialDays}-day free trial
            </div>
            <div className="pricing-feature-pill">
              {siteConfig.refundWindowDays}-day refund after purchase
            </div>
            <div className="pricing-feature-pill">No recurring subscription</div>
          </div>
        </article>
      </section>

      <section className="pricing-section">
        <div className="pricing-section-copy">
          <span className="pricing-kicker">Why buy now</span>
          <h2>Low-friction price. Clear upside.</h2>
          <p>
            Early supporters get the lowest public price before CursorTalk gets
            more capable and the price goes up.
          </p>
        </div>
        <div className="pricing-point-grid">
          {reasonsToBuyNow.map((item) => (
            <article className="pricing-point" key={item.title}>
              <h3>{item.title}</h3>
              <p>{item.body}</p>
            </article>
          ))}
        </div>
      </section>

      <section className="pricing-section">
        <div className="pricing-section-copy">
          <span className="pricing-kicker">FAQ</span>
          <h2>Four quick answers.</h2>
        </div>
        <div className="pricing-faq-card">
          {faqItems.map((item) => (
            <article className="pricing-faq-item" key={item.question}>
              <h3>{item.question}</h3>
              <p>{item.answer}</p>
            </article>
          ))}
        </div>
      </section>

      <SiteFooter />
    </main>
  );
}
