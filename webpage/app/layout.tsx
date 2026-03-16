import type { Metadata } from "next";
import Script from "next/script";
import "./globals.css";

export const metadata: Metadata = {
  title: "CursorTalk for macOS",
  description:
    "A native menu bar dictation app for macOS. CursorTalk runs fully on-device, supports multilingual dictation, and inserts text where your cursor already is.",
  icons: {
    icon: "/cursortalk-icon.png",
    apple: "/cursortalk-icon.png",
    shortcut: "/cursortalk-icon.png",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body>
        {children}
        <Script
          defer
          src="https://static.cloudflareinsights.com/beacon.min.js"
          data-cf-beacon='{"token":"385664480ce846ff95c950fb8da6a07a"}'
          strategy="afterInteractive"
        />
      </body>
    </html>
  );
}
