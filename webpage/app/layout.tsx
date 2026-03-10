import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "CursorTalk for macOS",
  description:
    "The fastest, most private voice-to-text engine for your Mac. Powered by on-device AI that types exactly where your cursor is.",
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
