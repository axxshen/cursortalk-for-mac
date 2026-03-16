export const siteConfig = {
  productName: "CursorTalk",
  tradingName: process.env.NEXT_PUBLIC_TRADING_NAME ?? "CursorTalk",
  creatorHandle: process.env.NEXT_PUBLIC_CREATOR_HANDLE ?? "@axxshen",
  githubUrl:
    process.env.NEXT_PUBLIC_GITHUB_URL ??
    "https://github.com/axxshen/cursortalk",
  downloadUrl:
    process.env.NEXT_PUBLIC_DOWNLOAD_URL ??
    "https://github.com/axxshen/cursortalk/releases/latest/download/CursorTalk.dmg",
  supportEmail:
    process.env.NEXT_PUBLIC_SUPPORT_EMAIL ?? "axxshen@outlook.com",
  siteUrl: process.env.NEXT_PUBLIC_SITE_URL ?? "https://cursortalk.app",
  priceLabel: process.env.NEXT_PUBLIC_PRICE_LABEL ?? "US$7.99",
  trialDays: 7,
  refundWindowDays: 14,
  licenseScope: "Single-Mac",
} as const;
