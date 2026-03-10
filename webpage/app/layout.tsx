import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "CursorTalk for macOS",
  description:
    "A polished release page framework for a macOS system-level product, built with Next.js and ready for Vercel.",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
