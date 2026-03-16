import { siteConfig } from "@/lib/site-config";
import Link from "next/link";

export function SiteFooter() {
  return (
    <footer className="site-footer">
      <div>
        <p className="footer-brand">CursorTalk for macOS</p>
        <p className="footer-copy">
          Native menu bar dictation • 100% offline • On-device transcription
        </p>
        <p className="footer-copy">
          Built by{" "}
          <a href={siteConfig.githubUrl} target="_blank" rel="noreferrer">
            {siteConfig.creatorHandle}
          </a>
        </p>
      </div>
      <nav className="footer-links" aria-label="Footer">
        <a href={siteConfig.downloadUrl} target="_blank" rel="noreferrer">
          Download
        </a>
        <Link href="/pricing">Pricing</Link>
        <Link href="/terms">Terms</Link>
        <Link href="/privacy">Privacy</Link>
        <Link href="/refunds">Refunds</Link>
      </nav>
    </footer>
  );
}
