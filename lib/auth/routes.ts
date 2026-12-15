/** Pages reachable without being signed in. Everything else is private. */
export const PUBLIC_PATHS = ["/", "/connexion", "/mot-de-passe-oublie", "/auth/confirm"] as const;

export const LOGIN_PATH = "/connexion";
export const HOME_PATH = "/espace";
export const FORGOT_PASSWORD_PATH = "/mot-de-passe-oublie";
export const NEW_PASSWORD_PATH = "/nouveau-mot-de-passe";
export const MFA_VERIFY_PATH = "/double-authentification";
export const MFA_ENROLL_PATH = "/double-authentification/activer";

export function isPublicPath(pathname: string): boolean {
  return (PUBLIC_PATHS as readonly string[]).includes(pathname);
}

/**
 * Returns a safe in-app path to go to after login. Only relative paths are
 * accepted, to prevent open redirects to another website.
 */
export function safeRedirectPath(value: unknown): string {
  if (typeof value !== "string" || value.length === 0) return HOME_PATH;
  // Must start with a single "/" (not "//" nor "/\" which browsers treat as another host)
  if (!value.startsWith("/") || value.startsWith("//") || value.startsWith("/\\")) {
    return HOME_PATH;
  }
  if (value === LOGIN_PATH || value.startsWith(`${LOGIN_PATH}?`)) return HOME_PATH;
  return value;
}
