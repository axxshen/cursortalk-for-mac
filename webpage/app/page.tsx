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
import { siteConfig } from "@/lib/site-config";

export default function Home() {
  return (
    <main className="page-shell" id="top">
      <SiteHeader />

      <section className="hero">
        <span className="eyebrow">CursorTalk for macOS</span>
        <h1>Talk once. Type anywhere.</h1>
        <p className="hero-text">
          A native menu bar dictation app that runs on-device and inserts text
          into the app you are already using.
        </p>
        <div className="hero-actions">
          <a
            className="primary-button"
            href={siteConfig.downloadUrl}
            target="_blank"
            rel="noreferrer"
          >
            Download for macOS
          </a>
        </div>
        <a className="hero-link" href="#overview">
          See details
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
          eyebrow="What it is"
          title="A fast local dictation tool for Mac."
          description="CursorTalk stays in the menu bar, listens locally, and inserts finished text where your cursor already is."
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
        <SectionTitle
          eyebrow="How it works"
          title="Three steps."
          description="Set it up once, then use it anywhere."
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
        <div className="language-panel">
          <div className="language-copy">
            <span className="eyebrow">Quick facts</span>
            <h2>Simple requirements. Useful languages.</h2>
            <p>
              Works on modern Macs and supports multilingual dictation with
              automatic language detection.
            </p>
            <div className="requirements-grid">
              {requirements.map((item) => (
                <div className="requirement-card" key={item}>
                  {item}
                </div>
              ))}
            </div>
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

      <section className="download-section" id="download">
        <div className="download-card">
          <span className="download-badge">Download</span>
          <h3>Download the app and try it.</h3>
          <p>
            {siteConfig.trialDays}-day trial, one-time license, and a direct
            DMG download.
          </p>
          <div className="download-actions">
            <a
              className="primary-button full-width"
              href={siteConfig.downloadUrl}
              target="_blank"
              rel="noreferrer"
            >
              Download CursorTalk.dmg
            </a>
          </div>
          <br/>
          <p className="download-meta">
            Single-Mac license • Local model • Trial included
          </p>
        </div>
      </section>

      <SiteFooter />
    </main>
  );
}
