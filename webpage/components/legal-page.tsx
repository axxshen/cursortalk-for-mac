import type { ReactNode } from "react";

import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";

type LegalPageProps = {
  eyebrow: string;
  title: string;
  summary: string;
  updatedLabel: string;
  children: ReactNode;
};

export function LegalPage({
  eyebrow,
  title,
  summary,
  updatedLabel,
  children,
}: LegalPageProps) {
  return (
    <main className="page-shell legal-page-shell">
      <SiteHeader />

      <section className="legal-hero">
        <span className="eyebrow">{eyebrow}</span>
        <h1>{title}</h1>
        <p>{summary}</p>
        <span className="legal-updated">{updatedLabel}</span>
      </section>

      <article className="legal-panel">{children}</article>

      <SiteFooter />
    </main>
  );
}
