import { expect } from "@playwright/test";
import { test } from "../fixtures.ts";

test("renders the home page", async ({ page }) => {
  await page.goto("/");
  const body = page.locator("body");
  await expect(body).toBeVisible();
  await expect(page).toHaveScreenshot("home.png");
});
