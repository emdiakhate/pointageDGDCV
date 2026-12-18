import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { Accueil } from "./Accueil";

describe("Page d'accueil", () => {
  it("affiche le nom de l'application en français", () => {
    render(<Accueil />);

    expect(screen.getByRole("heading", { level: 1, name: "Badge Pro" })).toBeInTheDocument();
    expect(screen.getByText(/Direction Générale du Cadre de Vie/)).toBeInTheDocument();
  });
});
