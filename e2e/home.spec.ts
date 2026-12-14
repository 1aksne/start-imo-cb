import { expect, test } from "@playwright/test";

test("home page renders the application name", async ({ page }) => {
  await page.goto("/");
  await expect(page).toHaveTitle("START IMMO CB");
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("START IMMO CB");
});
