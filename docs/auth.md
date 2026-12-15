# Authentication

Supabase Auth (e-mail + password) with cookie sessions handled by `@supabase/ssr`.

## How a request is protected

1. **Proxy** (`proxy.ts` → `lib/supabase/proxy.ts`) runs on every page: it
   refreshes the session cookies and redirects signed-out visitors to
   `/connexion?next=…`. Public pages are listed in `lib/auth/routes.ts`
   (everything else is private by default).
2. **Pages and Server Actions** call `getCurrentUser()` (`lib/auth/session.ts`),
   which verifies the token with `getClaims()` and redirects if needed. Never
   rely on the proxy alone.
3. **Database**: queries run as the signed-in user, so Row Level Security
   decides what is returned (see [permissions.md](permissions.md)).

After login, the `next` parameter is only followed if it is an in-app path
(`safeRedirectPath`), to prevent open redirects.

## Security policy

| Topic             | Policy                                                                                            |
| ----------------- | ------------------------------------------------------------------------------------------------- |
| Account creation  | Public sign-up **disabled**: accounts are created by invitation (server side)                     |
| Passwords         | 12 characters minimum, lower case + upper case + digits                                           |
| Wrong credentials | Same message whether the e-mail exists or not                                                     |
| Login attempts    | Limited by Supabase Auth: 30 sign-in attempts per 5 minutes per IP address, then HTTP 429         |
| Access token      | 1 hour, refreshed automatically (refresh tokens rotate, reuse detected)                           |
| Session lifetime  | Signed out after **12 h of inactivity**, and in any case after **7 days**                         |
| Sign out          | "Se déconnecter" (this device) and "Se déconnecter de tous les appareils" (revokes every session) |

Local values live in `supabase/config.jsonc` (`auth` section).

## Staging and production

`config.jsonc` only applies to the local stack. Apply the same settings in
each cloud project (Dashboard → Authentication):

- **Sign In / Providers**: disable "Allow new users to sign up".
- **Passwords**: minimum length 12, "Lowercase, uppercase letters and digits".
- **Rate Limits**: keep sign-in limit at 30 per 5 minutes (or lower).
- **Sessions**: time-box 168 h, inactivity timeout 12 h. ⚠️ Requires the
  Supabase **Pro** plan; on the free plan only the 1 h token + refresh applies.
- **URL Configuration**: Site URL = the app URL of the environment, and add it
  (with `/**`) to the redirect URLs.

## Demo accounts

See [supabase/README.md](../supabase/README.md) (local only).
