import type { Metadata } from "next";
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
      <body>{children}</body>
    </html>
  );
}
