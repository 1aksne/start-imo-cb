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

## Password reset

1. `/mot-de-passe-oublie`: the user enters his e-mail. The answer is the same
   whether an account exists or not.
2. Supabase sends the **recovery** e-mail
   ([`supabase/templates/recovery.html`](../supabase/templates/recovery.html)) with a
   link to `/auth/confirm?token_hash=…&type=recovery`.
3. `/auth/confirm` verifies the one-time token on the server (`verifyOtp`) and
   opens a session, then redirects to `/nouveau-mot-de-passe`. An invalid,
   expired or already used link leads back to the request page with a message.
4. `/nouveau-mot-de-passe` (private) sets the new password, then **signs out
   every other session**. Supabase sends a "password changed" notification
   ([`password_changed.html`](../supabase/templates/password_changed.html)).

The token-hash link is verified server side, so it works even if the e-mail is
opened in another browser than the one used for the request.

Locally, e-mails are caught by Mailpit: http://127.0.0.1:54324.

## Two-factor authentication (2FA)

TOTP codes from an authenticator app (Google Authenticator, Microsoft
Authenticator…), via Supabase Auth MFA.

- **Mandatory for admins.** After the password, an admin without 2FA is sent to
  `/double-authentification/activer` (QR code + manual key, confirmed by a first
  code). An admin with 2FA is sent to `/double-authentification` at every login.
- **Enforced by the database too**: admin rights require an `aal2` session, and
  an admin account in `aal1` can read nothing but its own profile and
  memberships (restrictive policies "admins need 2FA"). A stolen password alone
  gives no access to management data, even through the API.
- Tenants are not asked for 2FA. If an account has 2FA enabled, the code is
  required before changing the password after a reset.
- Codes: 6 digits, valid 30 seconds; repeated wrong codes are rate limited by
  Supabase Auth.

### Lost phone (admin)

There is no self-service recovery, on purpose. The project owner, after
checking the admin's identity by another channel:

1. Supabase Dashboard → Authentication → Users → the admin's account.
2. Delete her authenticator factor ("MFA factors").
3. At her next login, she is asked to enable 2FA again with her new phone.

## Security policy

| Topic             | Policy                                                                                            |
| ----------------- | ------------------------------------------------------------------------------------------------- |
| Account creation  | Public sign-up **disabled**: accounts are created by invitation (server side)                     |
| Passwords         | 12 characters minimum, lower case + upper case + digits                                           |
| Wrong credentials | Same message whether the e-mail exists or not                                                     |
| Login attempts    | Limited by Supabase Auth: 30 sign-in attempts per 5 minutes per IP address, then HTTP 429         |
| Access token      | 1 hour, refreshed automatically (refresh tokens rotate, reuse detected)                           |
| Session lifetime  | Signed out after **12 h of inactivity**, and in any case after **7 days**                         |
| Reset links       | Valid **30 minutes**, single use; at most one reset e-mail per minute per account                 |
| Two-factor auth   | Mandatory for admins (TOTP), checked by the app and by RLS                                        |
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
- **Emails → Templates → Reset password**: subject and body from
  `supabase/templates/recovery.html` (the link must use `{{ .TokenHash }}`, not
  `{{ .ConfirmationURL }}`).
- **Emails → Notifications**: enable "Password changed" with
  `supabase/templates/password_changed.html`.
- **Providers → Email**: email OTP expiration 1800 s; minimum interval between
  e-mails 60 s.
- **Multi-Factor**: "Authenticator app (TOTP)" enabled (default on cloud projects).
- **SMTP**: until the SCI's Brevo account exists, cloud projects use Supabase's
  built-in sender (a few e-mails per hour only, fine for testing).

## Demo accounts

See [supabase/README.md](../supabase/README.md) (local only).
