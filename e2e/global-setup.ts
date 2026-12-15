import { execSync } from "node:child_process";

// Demo manager from supabase/seed.sql
const ADMIN_ID = "a0000000-0000-4000-8000-000000000001";

function localSupabase() {
  const output = execSync("npx supabase status -o env", { encoding: "utf8" });
  const env = Object.fromEntries(
    output
      .split("\n")
      .map((line) => line.match(/^([A-Z_]+)="?(.*?)"?$/))
      .filter((match): match is RegExpMatchArray => match !== null)
      .map((match) => [match[1], match[2]]),
  );
  return { url: env.API_URL, secretKey: env.SECRET_KEY };
}

/**
 * Removes the demo manager's 2FA factors so every run starts from the
 * "first login" state. Uses the local secret key: never run against a cloud project.
 */
export default async function globalSetup() {
  const { url, secretKey } = localSupabase();
  if (!url?.startsWith("http://127.0.0.1")) {
    throw new Error(`E2E setup refuses to run against a non-local Supabase: ${url}`);
  }

  const headers = { apikey: secretKey, Authorization: `Bearer ${secretKey}` };
  const response = await fetch(`${url}/auth/v1/admin/users/${ADMIN_ID}`, { headers });
  if (!response.ok) throw new Error(`Cannot read demo manager: HTTP ${response.status}`);

  const user = (await response.json()) as { factors?: { id: string }[] };
  for (const factor of user.factors ?? []) {
    await fetch(`${url}/auth/v1/admin/users/${ADMIN_ID}/factors/${factor.id}`, {
      method: "DELETE",
      headers,
    });
  }
}
