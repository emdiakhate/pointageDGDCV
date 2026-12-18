import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import { Accueil } from "./agent/Accueil";
import "./index.css";

const racine = document.getElementById("racine");
if (!racine) {
  throw new Error("Élément #racine introuvable dans index.html");
}

createRoot(racine).render(
  <StrictMode>
    <Accueil />
  </StrictMode>,
);
