import { expect, test, type Page } from "@playwright/test";

// Demo accounts from supabase/seed.sql (local database only)
const ADMIN = { email: "gerante@demo.test", password: "demo-password" };
const TENANT = { email: "sam@demo.test", password: "demo-password" };

async function login(page: Page, { email, password }: { email: string; password: string }) {
  await page.getByLabel("E-mail").fill(email);
  await page.getByLabel("Mot de passe").fill(password);
  await page.getByRole("button", { name: "Se connecter" }).click();
}

test("a signed-out visitor is sent to the login page", async ({ page }) => {
  await page.goto("/espace");
  await expect(page).toHaveURL(/\/connexion\?next=%2Fespace$/);
  await expect(page.getByRole("heading", { name: "Connexion" })).toBeVisible();
});

test("a wrong password gives no access", async ({ page }) => {
  await page.goto("/connexion");
  await login(page, { email: ADMIN.email, password: "wrong-password" });
  await expect(page.getByText("E-mail ou mot de passe incorrect.")).toBeVisible();
  await expect(page).toHaveURL(/\/connexion/);

  await page.goto("/espace");
  await expect(page).toHaveURL(/\/connexion/);
});

test("a tenant signs in, then signs out", async ({ page }) => {
  await page.goto("/espace");
  await login(page, TENANT);

  await expect(page).toHaveURL(/\/espace$/);
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Bonjour Sam Essai");

  // A signed-in user does not see the login page again
  await page.goto("/connexion");
  await expect(page).toHaveURL(/\/espace$/);

  await page.getByRole("button", { name: "Se déconnecter", exact: true }).click();
  await expect(page).toHaveURL(/\/connexion$/);

  await page.goto("/espace");
  await expect(page).toHaveURL(/\/connexion/);
});

test("the manager's password alone does not open her space", async ({ page }) => {
  await page.goto("/connexion");
  await login(page, ADMIN);
  // 2FA enrollment or verification, depending on the run (see mfa.spec.ts)
  await expect(page).toHaveURL(/\/double-authentification/);
  await page.goto("/espace");
  await expect(page).toHaveURL(/\/double-authentification/);
});

test("a tenant sees his tenant role", async ({ page }) => {
  await page.goto("/connexion");
  await login(page, TENANT);
  await expect(page.getByText("Locataire — SCI Démo")).toBeVisible();
});

test("the login page never redirects to another website", async ({ page }) => {
  await page.goto("/connexion?next=//evil.example");
  await login(page, TENANT);
  await expect(page).toHaveURL(/localhost:3000\/espace$/);
});
