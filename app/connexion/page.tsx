import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";

import { FORGOT_PASSWORD_PATH } from "@/lib/auth/routes";

import { LoginForm } from "./login-form";

export const metadata: Metadata = { title: "Connexion — START IMMO CB" };

export default function LoginPage() {
  return (
    <main className="flex flex-1 items-center justify-center px-4 py-12">
      <div className="w-full max-w-sm">
        <h1 className="mb-6 text-2xl font-semibold tracking-tight">Connexion</h1>
        <Suspense>
          <LoginForm />
        </Suspense>
        <Link
          href={FORGOT_PASSWORD_PATH}
          className="mt-4 inline-block text-sm underline underline-offset-4"
        >
          Mot de passe oublié ?
        </Link>
      </div>
    </main>
  );
}
