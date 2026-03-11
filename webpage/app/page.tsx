import Link from "next/link";

import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";
import { SectionTitle } from "@/components/section-title";
import {
  features,
  requirements,
  specs,
  supportedLanguages,
  workflow,
} from "@/lib/site-content";

export default function Home() {
  return (
    <main className="page-shell" id="top">
      <SiteHeader />

      <section className="hero">
        <span className="eyebrow">CursorTalk for macOS</span>
        <h1>Talk once. Type anywhere.</h1>
        <p className="hero-text">
          A native menu bar dictation app for Mac that runs fully on-device,
          starts with one global shortcut, and inserts text exactly where you
          are working.
        </p>
        <div className="hero-actions">
          <Link className="primary-button" href="/pricing">
            View Pricing
          </Link>
          <Link className="secondary-button" href="/checkout">
            Secure Checkout
          </Link>
        </div>
        <a className="hero-link" href="#overview">
          Learn more
        </a>
        <div className="hero-stage">
          <div className="device-frame">
            <div className="device-window">
              <div className="window-bar">
                <span className="window-dot red" />
                <span className="window-dot amber" />
                <span className="window-dot green" />
              </div>
              <div className="window-content">
                <p className="window-label">
                  Native Swift app. Menu bar resident. One shortcut to start,
                  one shortcut to insert.
                </p>
                <div className="metric-row">
                  {specs.map((item) => (
                    <div key={item.label}>
                      <span>{item.label}</span>
                      <strong>{item.value}</strong>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          </div>
        </div>
      </section>

      <section className="content-section" id="overview">
        <SectionTitle
          eyebrow="Fully local"
          title="Built for writing directly into the apps you already use."
          description="CursorTalk is not a transcription website. It is a native macOS dictation utility that stays in the menu bar, listens locally, and pastes finished text into the current app when you stop recording."
        />
      </section>

      <section className="content-section" id="features">
        <div className="feature-grid">
          {features.map((feature) => (
            <article className="feature-card" key={feature.title}>
              <span className="feature-kicker">{feature.kicker}</span>
              <h3>{feature.title}</h3>
              <p>{feature.body}</p>
            </article>
          ))}
        </div>
      </section>

      <section className="content-section">
        <div className="language-panel">
          <div className="language-copy">
            <span className="eyebrow">Supported languages</span>
            <h2>Powered by the multilingual SenseVoice model.</h2>
            <p>
              The current local model supports automatic language detection and
              direct dictation in the languages below.
            </p>
          </div>
          <div className="language-chips">
            {supportedLanguages.map((language) => (
              <span className="language-chip" key={language}>
                {language}
              </span>
            ))}
          </div>
        </div>
      </section>

      <section className="content-section">
        <div className="showcase-panel">
          <div className="showcase-copy">
            <span className="eyebrow">Made for Mac</span>
            <h2>Native feel. Minimal surface area.</h2>
            <p>
              CursorTalk is designed around the real use case: you are already
              inside another app, so the product should stay small, clear, and
              out of your way until you need to speak.
            </p>
          </div>
          <div className="showcase-card">
            <span>What it actually does</span>
            <strong>
              Toggle dictation globally, process speech locally, and insert the
              result into the focused app.
            </strong>
          </div>
        </div>
      </section>

      <section className="content-section">
        <SectionTitle
          eyebrow="Simple workflow"
          title="Three steps, then it stays out of the way."
          description="CursorTalk should feel like infrastructure: set it up once, then use the shortcut from anywhere on your Mac."
        />
        <div className="workflow-grid">
          {workflow.map((item) => (
            <article className="workflow-card" key={item.step}>
              <span className="workflow-step">{item.step}</span>
              <h3>{item.title}</h3>
              <p>{item.body}</p>
            </article>
          ))}
        </div>
      </section>

      <section className="content-section">
        <SectionTitle
          eyebrow="Requirements"
          title="What you need to run CursorTalk"
          description="The app is local-first, but it still needs the normal macOS permissions required to listen and type."
        />
        <div className="requirements-grid">
          {requirements.map((item) => (
            <div className="requirement-card" key={item}>
              {item}
            </div>
          ))}
        </div>
      </section>

      <section className="download-section" id="pricing">
        <div className="download-card">
          <span className="download-badge">Direct sale</span>
          <h3>One-time license. Local AI. No subscription required.</h3>
          <p>
            CursorTalk currently ships with a free trial and a one-time license
            flow. Buy once, activate this Mac, and keep dictation local.
          </p>
          <div className="download-actions">
            <Link className="primary-button full-width" href="/pricing">
              Review Pricing
            </Link>
            <Link className="secondary-button full-width" href="/checkout">
              Open Secure Checkout
            </Link>
          </div>
          <p className="download-meta">
            Single-Mac license • Local model • Trial available
          </p>
          <p className="download-legal">
            Terms, privacy, and refund details are published for purchase
            review.
          </p>
        </div>
      </section>

      <SiteFooter />
    </main>
  );
}
