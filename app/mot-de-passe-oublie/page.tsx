import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import { LOGIN_PATH } from "@/lib/auth/routes";

import { InvalidLinkNotice } from "./invalid-link-notice";
import { ResetRequestForm } from "./reset-request-form";

export const metadata: Metadata = { title: "Mot de passe oublié — START IMMO CB" };

export default function ForgotPasswordPage() {
  return (
    <main className="flex flex-1 items-center justify-center px-4 py-12">
      <div className="flex w-full max-w-sm flex-col gap-6">
        <h1 className="text-2xl font-semibold tracking-tight">Mot de passe oublié</h1>
        <Suspense>
          <InvalidLinkNotice />
        </Suspense>
        <p className="text-sm text-zinc-600 dark:text-zinc-400">
          Indiquez l&apos;e-mail de votre compte : nous vous enverrons un lien pour choisir un
          nouveau mot de passe.
        </p>
        <ResetRequestForm />
        <Link href={LOGIN_PATH} className="text-sm underline underline-offset-4">
          Retour à la connexion
        </Link>
      </div>
    </main>
  );
}
