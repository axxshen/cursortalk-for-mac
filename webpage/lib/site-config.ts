export const siteConfig = {
  productName: "CursorTalk",
  tradingName: process.env.NEXT_PUBLIC_TRADING_NAME ?? "CursorTalk",
  publicBusinessName:
    process.env.NEXT_PUBLIC_PUBLIC_BUSINESS_NAME ?? "AXXSHEN Software",
  businessName: process.env.NEXT_PUBLIC_BUSINESS_NAME ?? "axxshen",
  githubUrl: process.env.NEXT_PUBLIC_GITHUB_URL ?? "https://github.com/axxshen",
  supportEmail:
    process.env.NEXT_PUBLIC_SUPPORT_EMAIL ?? "support@cursortalk.app",
  siteUrl: process.env.NEXT_PUBLIC_SITE_URL ?? "https://cursortalk.app",
  priceLabel: process.env.NEXT_PUBLIC_PRICE_LABEL ?? "Shown at checkout",
  trialDays: 7,
  refundWindowDays: 14,
  licenseScope: "Single-Mac",
} as const;
