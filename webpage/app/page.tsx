import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";
import { SectionTitle } from "@/components/section-title";
import { features, specs } from "@/lib/site-content";

export default function Home() {
  return (
    <main className="page-shell" id="top">
      <SiteHeader />

      <section className="hero">
        <span className="eyebrow">CursorTalk for macOS</span>
        <h1>Talk. Type. Anywhere.</h1>
        <p className="hero-text">
          The fastest, most private voice-to-text engine for your Mac. Powered
          by on-device AI that types exactly where your cursor is. No cloud. No
          latency.
        </p>
        <div className="hero-actions">
          <a className="primary-button" href="#download">
            Download for macOS
          </a>
          <a className="secondary-button" href="#download">
            Buy License
          </a>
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
                  Built for absolute focus, zero latency, and system-level
                  presence.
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
          eyebrow="Zero cloud."
          title="Your voice. Your cursor. Zero cloud."
          description="CursorTalk bypasses the internet entirely. By running an advanced ONNX AI model directly on your Mac, it delivers unmatched dictation accuracy and absolute privacy. It replaces macOS built-in dictation with a tool built for professionals who cannot afford to wait."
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
        <div className="showcase-panel">
          <div className="showcase-copy">
            <span className="eyebrow">Made for Mac</span>
            <h2>Engineered for macOS.</h2>
            <p>
              A calm, native experience that stays completely out of your way
              until you need it. No distracting floating windows or bloated
              interfaces. Just a clean, minimal menu bar icon and instant text
              generation at your fingertips. Built with SwiftUI to feel like a
              natural extension of your Mac.
            </p>
          </div>
          <div className="showcase-card">
            <span>Native feel</span>
            <strong>
              Clean menu bar presence. Instant capture. Nothing unnecessary.
            </strong>
          </div>
        </div>
      </section>

      <section className="download-section" id="download">
        <div className="download-card">
          <span className="download-badge">Launch ready</span>
          <h3>Ready to type at the speed of thought?</h3>
          <p>
            Download the free trial to experience the speed, or unlock the full
            local AI capability with a lifetime license key.
          </p>
          <div className="download-actions">
            <button className="primary-button full-width" type="button">
              Download CursorTalk
            </button>
            <button className="secondary-button full-width" type="button">
              Buy License
            </button>
          </div>
          <p className="download-meta">
            Apple Silicon + Intel • Requires macOS 13+
          </p>
        </div>
      </section>

      <SiteFooter />
    </main>
  );
}
