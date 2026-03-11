import Image from "next/image";
import Link from "next/link";

export function SiteHeader() {
  return (
    <header className="site-header">
      <Link className="brand" href="/" aria-label="CursorTalk home">
        <Image
          src="/cursortalk-icon.png"
          alt="CursorTalk icon"
          width={28}
          height={28}
          className="brand-icon"
          priority
        />
        <strong>CursorTalk</strong>
      </Link>
      <div className="header-actions">
        <Link className="header-link" href="/pricing">
          Pricing
        </Link>
        <Link className="header-link" href="/terms">
          Terms
        </Link>
        <Link className="header-cta" href="/checkout">
          Checkout
        </Link>
      </div>
    </header>
  );
}
