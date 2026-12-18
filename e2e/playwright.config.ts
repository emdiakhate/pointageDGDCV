import { defineConfig, devices } from "@playwright/test";

// L'application doit déjà tourner (docker compose -f deploy/compose.yaml up --build) :
// les tests passent par Caddy, comme un vrai téléphone.
const adresse = process.env.BADGEPRO_E2E_ADRESSE ?? "http://localhost:8080";

export default defineConfig({
  testDir: "parcours",
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 1 : 0,
  reporter: process.env.CI ? [["list"], ["html", { open: "never" }]] : "list",
  use: {
    baseURL: adresse,
    locale: "fr-FR",
    timezoneId: "Africa/Dakar",
    trace: "on-first-retry",
  },
  projects: [{ name: "chromium", use: { ...devices["Desktop Chrome"] } }],
});
