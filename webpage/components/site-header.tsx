import Image from "next/image";

export function SiteHeader() {
  return (
    <header className="site-header">
      <a className="brand" href="#top" aria-label="CursorTalk home">
        <Image
          src="/cursortalk-icon.png"
          alt="CursorTalk icon"
          width={28}
          height={28}
          className="brand-icon"
          priority
        />
        <strong>CursorTalk</strong>
      </a>
      <div className="header-actions">
        <a className="header-link" href="#download">
          Buy License
        </a>
        <a className="header-cta" href="#download">
          Download
        </a>
      </div>
    </header>
  );
}
