"use client";

import { useSearchParams } from "next/navigation";
import { useActionState } from "react";

import { verifyMfa, type MfaCodeState } from "./actions";
import { CodeField } from "./code-field";

const initialState: MfaCodeState = { error: null };

export function VerifyForm() {
  const searchParams = useSearchParams();
  const [state, formAction, pending] = useActionState(verifyMfa, initialState);

  return (
    <form action={formAction} className="flex flex-col gap-4" noValidate>
      <input type="hidden" name="next" value={searchParams.get("next") ?? ""} />
      <CodeField />
      {state.error && <p className="text-sm text-red-700 dark:text-red-400">{state.error}</p>}
      <button
        type="submit"
        disabled={pending}
        className="rounded-md bg-zinc-900 px-4 py-2 font-medium text-white disabled:opacity-60 dark:bg-zinc-100 dark:text-zinc-900"
      >
        {pending ? "Vérification…" : "Valider"}
      </button>
    </form>
  );
}
