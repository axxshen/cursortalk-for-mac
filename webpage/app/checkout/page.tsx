import { Suspense } from "react";

import { SiteFooter } from "@/components/site-footer";
import { SiteHeader } from "@/components/site-header";
import { CheckoutLauncher } from "@/components/checkout-launcher";

export default function CheckoutPage() {
  return (
    <main className="page-shell checkout-page-shell">
      <SiteHeader />
      <Suspense>
        <CheckoutLauncher />
      </Suspense>
      <SiteFooter />
    </main>
  );
}
