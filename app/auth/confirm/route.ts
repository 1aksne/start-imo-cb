import type { EmailOtpType } from "@supabase/supabase-js";
import { NextResponse, type NextRequest } from "next/server";

import { FORGOT_PASSWORD_PATH, NEW_PASSWORD_PATH, safeRedirectPath } from "@/lib/auth/routes";
import { createClient } from "@/lib/supabase/server";

const ALLOWED_TYPES: EmailOtpType[] = ["recovery", "invite", "email"];

/**
 * Target of the links sent by e-mail (password reset, later invitations).
 * Verifies the one-time token server side and opens a session.
 */
export async function GET(request: NextRequest) {
  const { searchParams } = request.nextUrl;
  const tokenHash = searchParams.get("token_hash");
  const type = searchParams.get("type") as EmailOtpType | null;

  if (tokenHash && type && ALLOWED_TYPES.includes(type)) {
    const supabase = await createClient();
    const { error } = await supabase.auth.verifyOtp({ type, token_hash: tokenHash });

    if (!error) {
      const next = type === "recovery" ? NEW_PASSWORD_PATH : searchParams.get("next");
      return NextResponse.redirect(new URL(safeRedirectPath(next), request.url));
    }
  }

  const failure = new URL(FORGOT_PASSWORD_PATH, request.url);
  failure.searchParams.set("erreur", "lien");
  return NextResponse.redirect(failure);
}
