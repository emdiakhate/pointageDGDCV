import { expect, test } from "@playwright/test";

test("la page d'accueil est servie par l'application à travers Caddy", async ({
  page,
}) => {
  await page.goto("/");

  await expect(page).toHaveTitle("Badge Pro");
  await expect(
    page.getByRole("heading", { level: 1, name: "Badge Pro" }),
  ).toBeVisible();
});

test("la sonde de santé répond UP", async ({ request }) => {
  const reponse = await request.get("/actuator/health");

  expect(reponse.ok()).toBe(true);
  expect(await reponse.json()).toMatchObject({ status: "UP" });
});
