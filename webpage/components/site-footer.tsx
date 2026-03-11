import { siteConfig } from "@/lib/site-config";
import Link from "next/link";

export function SiteFooter() {
  return (
    <footer className="site-footer">
      <div>
        <p className="footer-brand">CursorTalk for macOS</p>
        <p className="footer-copy">
          Native menu bar dictation • 100% offline • SenseVoice on-device
        </p>
        <p className="footer-copy">
          Operated by {siteConfig.publicBusinessName} • Legal name:{" "}
          {siteConfig.businessName} •{" "}
          <a href={siteConfig.githubUrl} target="_blank" rel="noreferrer">
            GitHub
          </a>
        </p>
      </div>
      <nav className="footer-links" aria-label="Footer">
        <Link href="/pricing">Pricing</Link>
        <Link href="/checkout">Checkout</Link>
        <Link href="/terms">Terms</Link>
        <Link href="/privacy">Privacy</Link>
        <Link href="/refunds">Refunds</Link>
      </nav>
    </footer>
  );
}
