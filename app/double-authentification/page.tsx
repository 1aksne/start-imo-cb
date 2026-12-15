import type { Metadata } from "next";
import { Suspense } from "react";

import { VerifyForm } from "./verify-form";

export const metadata: Metadata = { title: "Double authentification — START IMMO CB" };

export default function MfaVerifyPage() {
  return (
    <>
      <h1 className="text-2xl font-semibold tracking-tight">Double authentification</h1>
      <p className="text-sm text-zinc-600 dark:text-zinc-400">
        Ouvrez votre application d&apos;authentification et saisissez le code affiché pour START
        IMMO CB.
      </p>
      <Suspense>
        <VerifyForm />
      </Suspense>
    </>
  );
}
