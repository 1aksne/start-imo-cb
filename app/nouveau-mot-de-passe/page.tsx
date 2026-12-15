import type { Metadata } from "next";

import { NewPasswordForm } from "./new-password-form";

export const metadata: Metadata = { title: "Nouveau mot de passe — START IMMO CB" };

// Private page: reached after the reset link opened a session (see /auth/confirm).
export default function NewPasswordPage() {
  return (
    <main className="flex flex-1 items-center justify-center px-4 py-12">
      <div className="flex w-full max-w-sm flex-col gap-6">
        <h1 className="text-2xl font-semibold tracking-tight">Choisir un nouveau mot de passe</h1>
        <NewPasswordForm />
      </div>
    </main>
  );
}
