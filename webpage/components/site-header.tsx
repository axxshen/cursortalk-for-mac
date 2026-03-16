import Image from "next/image";
import Link from "next/link";

import { siteConfig } from "@/lib/site-config";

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
        <a
          className="header-cta"
          href={siteConfig.downloadUrl}
          target="_blank"
          rel="noreferrer"
        >
          Download
        </a>
      </div>
    </header>
  );
}
