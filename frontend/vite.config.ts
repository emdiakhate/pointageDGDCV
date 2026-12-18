/// <reference types="vitest/config" />
import tailwindcss from "@tailwindcss/vite";
import react from "@vitejs/plugin-react";
import { defineConfig } from "vite";

// En développement (npm run dev), l'API est servie par le serveur Spring Boot sur le port 8080.
const serveur = "http://localhost:8080";

export default defineConfig({
  plugins: [react(), tailwindcss()],
  server: {
    proxy: {
      "/api": serveur,
      "/actuator": serveur,
    },
  },
  test: {
    environment: "jsdom",
    setupFiles: ["./src/test/preparation.ts"],
  },
});
