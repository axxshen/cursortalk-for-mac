import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";
import { SectionTitle } from "@/components/section-title";
import { highlights, metrics } from "@/lib/site-content";

export default function Home() {
  return (
    <main className="page-shell" id="top">
      <SiteHeader />

      <section className="hero">
        <span className="eyebrow">macOS Product Page</span>
        <h1>Less website. More product.</h1>
        <p className="hero-text">
          A simpler single-page release layout with the kind of restraint,
          spacing, and clarity people expect from a premium Mac app.
        </p>
        <div className="hero-actions">
          <a className="primary-button" href="#download">
            Download
          </a>
          <a className="secondary-button" href="#overview">
            Learn more
          </a>
        </div>
        <div className="hero-stage">
          <div className="device-frame">
            <div className="device-window">
              <div className="window-bar">
                <span className="window-dot red" />
                <span className="window-dot amber" />
                <span className="window-dot green" />
              </div>
              <div className="window-content">
                <p className="window-label">CursorTalk for macOS</p>
                <h2>Built for focus, speed, and system-level presence.</h2>
                <div className="metric-row">
                  {metrics.map((item) => (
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
          eyebrow="Overview"
          title="A clean story on a single page"
          description="The layout is intentionally lighter, with fewer blocks and more breathing room. It is designed to let the product feel expensive instead of over-explained."
        />
        <div className="feature-grid">
          {highlights.map((card) => (
            <article className="feature-card" key={card.title}>
              <h3>{card.title}</h3>
              <p>{card.description}</p>
            </article>
          ))}
        </div>
      </section>

      <section className="content-section">
        <div className="showcase-panel">
          <div className="showcase-copy">
            <span className="eyebrow">Made for the Mac</span>
            <h2>Large type. Calm rhythm. One decisive call to action.</h2>
            <p>
              Instead of stacking too many sections, this version gives the page
              a more product-first shape. It works well for a launch, beta page,
              or download page.
            </p>
          </div>
          <div className="showcase-card">
            <span>Designed for a premium desktop feel</span>
            <strong>Minimal navigation, simple hierarchy, clean spacing.</strong>
          </div>
        </div>
      </section>

      <section className="download-section" id="download">
        <div className="download-card">
          <span className="download-badge">Ready to deploy</span>
          <h3>Available for macOS.</h3>
          <p>
            Replace this placeholder with your real installer, TestFlight-style
            beta link, or waitlist action.
          </p>
          <button className="primary-button full-width" type="button">
            Download for macOS
          </button>
          <div className="compatibility">
            <div>
              <span>Recommended</span>
              <strong>Apple Silicon + Intel</strong>
            </div>
            <div>
              <span>Minimum OS</span>
              <strong>macOS Sonoma</strong>
            </div>
          </div>
        </div>
      </section>

      <SiteFooter />
    </main>
  );
}
