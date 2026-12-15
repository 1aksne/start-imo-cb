"use client";

import { useActionState, useState, useTransition } from "react";

import {
  confirmEnrollment,
  startEnrollment,
  type EnrollmentStart,
  type MfaCodeState,
} from "../actions";
import { CodeField } from "../code-field";

const initialState: MfaCodeState = { error: null };

export function EnrollForm() {
  const [enrollment, setEnrollment] = useState<EnrollmentStart | null>(null);
  const [starting, startTransition] = useTransition();
  const [state, formAction, pending] = useActionState(confirmEnrollment, initialState);

  if (!enrollment || enrollment.error !== null) {
    return (
      <div className="flex flex-col gap-4">
        {enrollment?.error && (
          <p className="text-sm text-red-700 dark:text-red-400">{enrollment.error}</p>
        )}
        <button
          type="button"
          disabled={starting}
          onClick={() => startTransition(async () => setEnrollment(await startEnrollment()))}
          className="rounded-md bg-zinc-900 px-4 py-2 font-medium text-white disabled:opacity-60 dark:bg-zinc-100 dark:text-zinc-900"
        >
          {starting ? "Préparation…" : "Afficher le QR code"}
        </button>
      </div>
    );
  }

  return (
    <div className="flex flex-col gap-6">
      <ol className="list-decimal space-y-2 pl-5 text-sm">
        <li>
          Installez une application d&apos;authentification sur votre téléphone (Google
          Authenticator, Microsoft Authenticator…).
        </li>
        <li>Scannez ce QR code avec l&apos;application :</li>
      </ol>

      {/* eslint-disable-next-line @next/next/no-img-element -- inline SVG data URL from Supabase */}
      <img
        src={enrollment.qrCode}
        alt="QR code à scanner avec votre application d'authentification"
        width={192}
        height={192}
        className="self-center rounded-md bg-white p-2"
      />

      <details className="text-sm">
        <summary className="cursor-pointer">
          Impossible de scanner ? Saisir la clé à la main
        </summary>
        <code data-testid="totp-secret" className="mt-2 block font-mono break-all">
          {enrollment.secret}
        </code>
      </details>

      <form action={formAction} className="flex flex-col gap-4" noValidate>
        <input type="hidden" name="factorId" value={enrollment.factorId} />
        <p className="text-sm">3. Saisissez le code affiché par l&apos;application :</p>
        <CodeField />
        {state.error && <p className="text-sm text-red-700 dark:text-red-400">{state.error}</p>}
        <button
          type="submit"
          disabled={pending}
          className="rounded-md bg-zinc-900 px-4 py-2 font-medium text-white disabled:opacity-60 dark:bg-zinc-100 dark:text-zinc-900"
        >
          {pending ? "Vérification…" : "Activer la double authentification"}
        </button>
      </form>
    </div>
  );
}
