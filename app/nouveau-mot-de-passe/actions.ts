"use server";

import { redirect } from "next/navigation";

import { HOME_PATH, LOGIN_PATH, MFA_VERIFY_PATH, NEW_PASSWORD_PATH } from "@/lib/auth/routes";
import { createClient } from "@/lib/supabase/server";

export type NewPasswordState = { error: string | null };

const MIN_LENGTH = 12;

export async function updatePassword(
  _prev: NewPasswordState,
  formData: FormData,
): Promise<NewPasswordState> {
  const password = String(formData.get("password") ?? "");
  const confirmation = String(formData.get("confirmation") ?? "");

  if (password !== confirmation) {
    return { error: "Les deux mots de passe ne sont pas identiques." };
  }
  if (password.length < MIN_LENGTH) {
    return { error: `Le mot de passe doit contenir au moins ${MIN_LENGTH} caractères.` };
  }

  const supabase = await createClient();
  const { data } = await supabase.auth.getClaims();
  if (!data?.claims?.sub) {
    redirect(LOGIN_PATH);
  }

  // An account protected by 2FA must enter its code before changing the password.
  const { data: aal } = await supabase.auth.mfa.getAuthenticatorAssuranceLevel();
  if (aal?.currentLevel !== "aal2" && aal?.nextLevel === "aal2") {
    redirect(`${MFA_VERIFY_PATH}?next=${encodeURIComponent(NEW_PASSWORD_PATH)}`);
  }

  const { error } = await supabase.auth.updateUser({ password });
  if (error) {
    if (error.code === "weak_password") {
      return {
        error:
          "Mot de passe trop faible : utilisez au moins 12 caractères avec des minuscules, des majuscules et des chiffres.",
      };
    }
    if (error.code === "same_password") {
      return { error: "Choisissez un mot de passe différent de l'ancien." };
    }
    return { error: "Le mot de passe n'a pas pu être modifié. Réessayez." };
  }

  // Close every other session: whoever knew the old password is logged out.
  await supabase.auth.signOut({ scope: "others" });

  redirect(`${HOME_PATH}?mot-de-passe=modifie`);
}
