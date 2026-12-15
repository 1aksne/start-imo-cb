import type { Metadata } from "next";
import { Suspense } from "react";

import { getCurrentUser } from "@/lib/auth/session";

import { signOutEverywhere } from "./actions";
import { PasswordChangedNotice } from "./password-changed-notice";

export const metadata: Metadata = { title: "Mon espace — START IMMO CB" };

const ROLE_LABELS = { admin: "Gérante", tenant: "Locataire" } as const;

export default function HomePage() {
  return (
    <div className="mx-auto flex max-w-2xl flex-col gap-8">
      <Suspense>
        <PasswordChangedNotice />
      </Suspense>
      <Suspense fallback={<p>Chargement…</p>}>
        <Welcome />
      </Suspense>

      <section className="flex flex-col gap-2 border-t border-zinc-200 pt-6 dark:border-zinc-800">
        <h2 className="font-medium">Sécurité</h2>
        <p className="text-sm text-zinc-600 dark:text-zinc-400">
          Vous avez utilisé un appareil partagé ou perdu votre téléphone ? Fermez toutes vos
          sessions ouvertes.
        </p>
        <form action={signOutEverywhere}>
          <button type="submit" className="text-sm underline underline-offset-4">
            Se déconnecter de tous les appareils
          </button>
        </form>
      </section>
    </div>
  );
}

async function Welcome() {
  const user = await getCurrentUser();

  return (
    <section className="flex flex-col gap-2">
      <h1 className="text-2xl font-semibold tracking-tight">
        Bonjour {user.fullName ?? user.email}
      </h1>
      {user.memberships.length === 0 ? (
        <p>Votre compte n&apos;est rattaché à aucune organisation.</p>
      ) : (
        <ul className="text-zinc-600 dark:text-zinc-400">
          {user.memberships.map((m) => (
            <li key={m.organizationId}>
              {ROLE_LABELS[m.role]} — {m.organizationName}
            </li>
          ))}
        </ul>
      )}
    </section>
  );
}
