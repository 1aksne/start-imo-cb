"use client";

import { useActionState } from "react";

import { requestPasswordReset, type ResetRequestState } from "./actions";

const initialState: ResetRequestState = { sent: false, error: null };

export function ResetRequestForm() {
  const [state, formAction, pending] = useActionState(requestPasswordReset, initialState);

  if (state.sent) {
    return (
      <p role="status">
        Si un compte existe pour cette adresse, vous allez recevoir un e-mail avec un lien pour
        choisir un nouveau mot de passe. Le lien est valable 30 minutes.
      </p>
    );
  }

  return (
    <form action={formAction} className="flex flex-col gap-4" noValidate>
      <div className="flex flex-col gap-1">
        <label htmlFor="email" className="text-sm font-medium">
          E-mail
        </label>
        <input
          id="email"
          name="email"
          type="email"
          autoComplete="email"
          required
          className="rounded-md border border-zinc-300 px-3 py-2 dark:border-zinc-700 dark:bg-zinc-900"
        />
      </div>

      {state.error && <p className="text-sm text-red-700 dark:text-red-400">{state.error}</p>}

      <button
        type="submit"
        disabled={pending}
        className="rounded-md bg-zinc-900 px-4 py-2 font-medium text-white disabled:opacity-60 dark:bg-zinc-100 dark:text-zinc-900"
      >
        {pending ? "Envoi…" : "Recevoir un lien"}
      </button>
    </form>
  );
}
