import { expect, test, type Page } from "@playwright/test";

import { freshTotp } from "./support/totp";

// Demo manager from supabase/seed.sql; her 2FA is reset by e2e/global-setup.ts.
const ADMIN = { email: "gerante@demo.test", password: "demo-password" };

// The steps depend on each other (enroll, then verify) and on a single account.
test.describe.configure({ mode: "serial" });
test.skip(({ isMobile }) => isMobile, "single demo account: run on desktop only");

let secret = "";

async function login(page: Page) {
  await page.goto("/connexion");
  await page.getByLabel("E-mail").fill(ADMIN.email);
  await page.getByLabel("Mot de passe").fill(ADMIN.password);
  await page.getByRole("button", { name: "Se connecter" }).click();
}

test("the manager must enable 2FA at first login", async ({ page }) => {
  test.setTimeout(90_000);
  await login(page);
  await expect(page).toHaveURL(/\/double-authentification\/activer$/);

  // No way around it: private pages send her back
  await page.goto("/espace");
  await expect(page).toHaveURL(/\/double-authentification\/activer$/);

  await page.getByRole("button", { name: "Afficher le QR code" }).click();
  await expect(page.getByAltText(/QR code/)).toBeVisible();
  await page.getByText("Impossible de scanner ?").click();
  secret = (await page.getByTestId("totp-secret").textContent())?.trim() ?? "";
  expect(secret).toMatch(/^[A-Z2-7]+=*$/);

  await page.getByLabel("Code à 6 chiffres").fill("000000");
  await page.getByRole("button", { name: "Activer la double authentification" }).click();
  await expect(page.getByText("Code incorrect ou expiré.")).toBeVisible();

  await page.getByLabel("Code à 6 chiffres").fill(await freshTotp(secret));
  await page.getByRole("button", { name: "Activer la double authentification" }).click();
  await expect(page).toHaveURL(/\/espace\?double-authentification=activee$/);
  await expect(page.getByText("La double authentification est activée.")).toBeVisible();
  await expect(page.getByText("Gérante — SCI Démo")).toBeVisible();
});

test("the manager enters a code at every login", async ({ page }) => {
  test.setTimeout(90_000);
  expect(secret, "previous test must have enrolled the app").not.toBe("");

  await login(page);
  await expect(page).toHaveURL(/\/double-authentification$/);

  await page.goto("/espace");
  await expect(page).toHaveURL(/\/double-authentification$/);

  await page.getByLabel("Code à 6 chiffres").fill("123456");
  await page.getByRole("button", { name: "Valider" }).click();
  await expect(page.getByText("Code incorrect ou expiré.")).toBeVisible();

  await page.getByLabel("Code à 6 chiffres").fill(await freshTotp(secret));
  await page.getByRole("button", { name: "Valider" }).click();
  await expect(page).toHaveURL(/\/espace$/);
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Bonjour Claire Démo");

  await page.getByRole("button", { name: "Se déconnecter", exact: true }).click();
  await expect(page).toHaveURL(/\/connexion$/);
});
