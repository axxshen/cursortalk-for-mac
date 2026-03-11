export const siteConfig = {
  productName: "CursorTalk",
  businessName: process.env.NEXT_PUBLIC_BUSINESS_NAME ?? "CursorTalk",
  supportEmail:
    process.env.NEXT_PUBLIC_SUPPORT_EMAIL ?? "support@cursortalk.app",
  siteUrl: process.env.NEXT_PUBLIC_SITE_URL ?? "https://cursortalk.app",
  priceLabel: process.env.NEXT_PUBLIC_PRICE_LABEL ?? "Shown at checkout",
  trialDays: 7,
  refundWindowDays: 14,
  licenseScope: "Single-Mac",
} as const;
