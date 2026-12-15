import "server-only";

import { redirect } from "next/navigation";

import type { Database } from "@/lib/supabase/database.types";
import { createClient } from "@/lib/supabase/server";

import { LOGIN_PATH } from "./routes";

export type MemberRole = Database["public"]["Enums"]["member_role"];

export type CurrentUser = {
  id: string;
  email: string;
  fullName: string | null;
  memberships: { organizationId: string; organizationName: string; role: MemberRole }[];
};

/**
 * Returns the signed-in user, or redirects to the login page.
 * Data Access Layer: every private page and Server Action goes through here
 * rather than trusting the client.
 */
export async function getCurrentUser(): Promise<CurrentUser> {
  const supabase = await createClient();

  // getClaims() verifies the token signature; never trust getSession() on the server.
  const { data, error } = await supabase.auth.getClaims();
  const claims = data?.claims;
  if (error || !claims?.sub) {
    redirect(LOGIN_PATH);
  }

  const [{ data: profile }, { data: memberships }] = await Promise.all([
    supabase.from("profiles").select("full_name").eq("id", claims.sub).maybeSingle(),
    supabase
      .from("memberships")
      .select("role, organization_id, organizations(name)")
      .eq("user_id", claims.sub),
  ]);

  return {
    id: claims.sub,
    email: typeof claims.email === "string" ? claims.email : "",
    fullName: profile?.full_name ?? null,
    memberships: (memberships ?? []).map((m) => ({
      organizationId: m.organization_id,
      organizationName: m.organizations?.name ?? "",
      role: m.role,
    })),
  };
}
