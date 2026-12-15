import { expect, test, type APIRequestContext } from "@playwright/test";

// Local Mailpit inbox started by `supabase start` (catches every e-mail sent locally)
const MAILPIT_URL = process.env.MAILPIT_URL ?? "http://127.0.0.1:54324";
const EMAIL = "camille@demo.test";

type MailpitSearch = { messages: { ID: string; Created: string }[] };

/** Waits for the newest e-mail sent to `to` after `since`, and returns its HTML. */
async function waitForEmail(request: APIRequestContext, to: string, since: Date) {
  let html = "";
  await expect
    .poll(
      async () => {
        const search = await request.get(`${MAILPIT_URL}/api/v1/search`, {
          params: { query: `to:${to}` },
        });
        const { messages } = (await search.json()) as MailpitSearch;
        const latest = messages.find((m) => new Date(m.Created) >= since);
        if (!latest) return false;
        const message = await request.get(`${MAILPIT_URL}/api/v1/message/${latest.ID}`);
        html = ((await message.json()) as { HTML: string }).HTML;
        return true;
      },
      { timeout: 15_000 },
    )
    .toBe(true);
  return html;
}

function extractResetLink(html: string) {
  const match = html.match(/href="([^"]*\/auth\/confirm[^"]*)"/);
  if (!match) throw new Error("No reset link found in the e-mail");
  return match[1].replaceAll("&amp;", "&");
}

test("an unknown e-mail gets the same answer as a known one", async ({ page }) => {
  await page.goto("/mot-de-passe-oublie");
  await page.getByLabel("E-mail").fill("personne@demo.test");
  await page.getByRole("button", { name: "Recevoir un lien" }).click();
  await expect(page.getByText("Si un compte existe pour cette adresse")).toBeVisible();
});

test("an invalid link is rejected", async ({ page }) => {
  await page.goto("/auth/confirm?token_hash=invalid&type=recovery");
  await expect(page).toHaveURL(/\/mot-de-passe-oublie\?erreur=lien$/);
  await expect(page.getByText("Ce lien n'est plus valable")).toBeVisible();
});

test("the new password page is private", async ({ page }) => {
  await page.goto("/nouveau-mot-de-passe");
  await expect(page).toHaveURL(/\/connexion/);
});

test("a tenant resets a forgotten password", async ({ page, request }, testInfo) => {
  // Reset e-mails are limited to one per minute per account: run on one device only.
  test.skip(testInfo.project.name !== "desktop-chrome", "one reset e-mail per minute");

  const since = new Date(Date.now() - 1000);
  await page.goto("/connexion");
  await page.getByRole("link", { name: "Mot de passe oublié ?" }).click();
  await expect(page.getByRole("heading", { name: "Mot de passe oublié" })).toBeVisible();
  await page.getByLabel("E-mail").fill(EMAIL);
  await page.getByRole("button", { name: "Recevoir un lien" }).click();
  await expect(page.getByText("Si un compte existe pour cette adresse")).toBeVisible();

  const link = extractResetLink(await waitForEmail(request, EMAIL, since));
  await page.goto(link);
  await expect(page).toHaveURL(/\/nouveau-mot-de-passe$/);

  // Mismatch and weak passwords are refused
  await page.getByLabel("Nouveau mot de passe").fill("Abcdefgh1234");
  await page.getByLabel("Confirmer le mot de passe").fill("Abcdefgh12345");
  await page.getByRole("button", { name: "Enregistrer le mot de passe" }).click();
  await expect(page.getByText("Les deux mots de passe ne sont pas identiques.")).toBeVisible();

  await page.getByLabel("Nouveau mot de passe").fill("abcdefghijkl");
  await page.getByLabel("Confirmer le mot de passe").fill("abcdefghijkl");
  await page.getByRole("button", { name: "Enregistrer le mot de passe" }).click();
  await expect(page.getByText("Mot de passe trop faible")).toBeVisible();

  const newPassword = `Nouveau${Date.now()}Mdp`;
  await page.getByLabel("Nouveau mot de passe").fill(newPassword);
  await page.getByLabel("Confirmer le mot de passe").fill(newPassword);
  await page.getByRole("button", { name: "Enregistrer le mot de passe" }).click();
  await expect(page).toHaveURL(/\/espace\?mot-de-passe=modifie$/);
  await expect(page.getByText("Votre mot de passe a été modifié.")).toBeVisible();

  // The link works only once
  await page.getByRole("button", { name: "Se déconnecter", exact: true }).click();
  await expect(page).toHaveURL(/\/connexion$/);
  await page.goto(link);
  await expect(page).toHaveURL(/\/mot-de-passe-oublie\?erreur=lien$/);

  // The new password works
  await page.goto("/connexion");
  await page.getByLabel("E-mail").fill(EMAIL);
  await page.getByLabel("Mot de passe").fill(newPassword);
  await page.getByRole("button", { name: "Se connecter" }).click();
  await expect(page.getByText("Locataire — SCI Démo")).toBeVisible();
});
