"use server";

import { redirect } from "next/navigation";

import { safeRedirectPath } from "@/lib/auth/routes";
import { createClient } from "@/lib/supabase/server";

export type SignInState = { error: string | null; email: string };

export async function signIn(_prev: SignInState, formData: FormData): Promise<SignInState> {
  const email = String(formData.get("email") ?? "").trim();
  const password = String(formData.get("password") ?? "");

  if (!email || !password) {
    return { error: "Renseignez votre e-mail et votre mot de passe.", email };
  }

  const supabase = await createClient();
  const { error } = await supabase.auth.signInWithPassword({ email, password });

  if (error) {
    // Same message whether the e-mail exists or not, to avoid revealing accounts.
    const message =
      error.status === 429
        ? "Trop de tentatives de connexion. Patientez quelques minutes avant de réessayer."
        : "E-mail ou mot de passe incorrect.";
    return { error: message, email };
  }

  redirect(safeRedirectPath(formData.get("next")));
}
