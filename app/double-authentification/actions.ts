"use server";

import { redirect } from "next/navigation";

import { HOME_PATH, LOGIN_PATH, MFA_ENROLL_PATH, safeRedirectPath } from "@/lib/auth/routes";
import { createClient } from "@/lib/supabase/server";

export type MfaCodeState = { error: string | null };

const CODE_PATTERN = /^\d{6}$/;

function readCode(formData: FormData) {
  return String(formData.get("code") ?? "").replace(/\s/g, "");
}

async function requireSignedIn() {
  const supabase = await createClient();
  const { data } = await supabase.auth.getClaims();
  if (!data?.claims?.sub) {
    redirect(LOGIN_PATH);
  }
  return supabase;
}

function codeError(status: number | undefined): MfaCodeState {
  return {
    error:
      status === 429
        ? "Trop de tentatives. Patientez quelques minutes avant de réessayer."
        : "Code incorrect ou expiré. Saisissez le code actuellement affiché par votre application.",
  };
}

/** Verifies a code from the already enrolled authenticator app (aal1 → aal2). */
export async function verifyMfa(_prev: MfaCodeState, formData: FormData): Promise<MfaCodeState> {
  const code = readCode(formData);
  if (!CODE_PATTERN.test(code)) {
    return { error: "Le code contient 6 chiffres." };
  }

  const supabase = await requireSignedIn();
  const { data: factors } = await supabase.auth.mfa.listFactors();
  const factor = factors?.totp[0];
  if (!factor) {
    redirect(MFA_ENROLL_PATH);
  }

  const { error } = await supabase.auth.mfa.challengeAndVerify({ factorId: factor.id, code });
  if (error) return codeError(error.status);

  redirect(safeRedirectPath(formData.get("next")));
}

export type EnrollmentStart =
  { factorId: string; qrCode: string; secret: string; error: null } | { error: string };

/** Creates a new authenticator factor and returns its QR code. */
export async function startEnrollment(): Promise<EnrollmentStart> {
  const supabase = await requireSignedIn();
  const { data: factors } = await supabase.auth.mfa.listFactors();

  if (factors?.totp.length) {
    // Already protected: verify instead of enrolling a second app.
    redirect(HOME_PATH);
  }

  // Remove factors left unverified by a previous, abandoned attempt.
  for (const factor of factors?.all ?? []) {
    if (factor.factor_type === "totp" && factor.status === "unverified") {
      await supabase.auth.mfa.unenroll({ factorId: factor.id });
    }
  }

  const { data, error } = await supabase.auth.mfa.enroll({
    factorType: "totp",
    issuer: "START IMMO CB",
    friendlyName: "Application d'authentification",
  });
  if (error || !data) {
    return { error: "Impossible de démarrer l'activation. Réessayez dans quelques instants." };
  }

  return { factorId: data.id, qrCode: data.totp.qr_code, secret: data.totp.secret, error: null };
}

/** Confirms the new factor with a first code; the session becomes aal2. */
export async function confirmEnrollment(
  _prev: MfaCodeState,
  formData: FormData,
): Promise<MfaCodeState> {
  const factorId = String(formData.get("factorId") ?? "");
  const code = readCode(formData);
  if (!CODE_PATTERN.test(code)) {
    return { error: "Le code contient 6 chiffres." };
  }

  const supabase = await requireSignedIn();
  const { error } = await supabase.auth.mfa.challengeAndVerify({ factorId, code });
  if (error) return codeError(error.status);

  redirect(`${HOME_PATH}?double-authentification=activee`);
}
