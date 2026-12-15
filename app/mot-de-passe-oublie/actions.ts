"use server";

import { createClient } from "@/lib/supabase/server";

export type ResetRequestState = { sent: boolean; error: string | null };

export async function requestPasswordReset(
  _prev: ResetRequestState,
  formData: FormData,
): Promise<ResetRequestState> {
  const email = String(formData.get("email") ?? "").trim();
  if (!email) {
    return { sent: false, error: "Renseignez votre e-mail." };
  }

  const supabase = await createClient();
  // The link in the e-mail comes from the "recovery" template (supabase/templates/recovery.html).
  const { error } = await supabase.auth.resetPasswordForEmail(email);

  if (error?.status === 429) {
    return {
      sent: false,
      error: "Trop de demandes. Patientez quelques minutes avant de réessayer.",
    };
  }

  // Same answer whether the account exists or not, to avoid revealing accounts.
  return { sent: true, error: null };
}
