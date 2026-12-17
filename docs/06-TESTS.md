# 06 · Stratégie de tests

Principe : **une règle de gestion sans test n'existe pas.** Les tests des règles (RG-…) sont écrits **avant** le code qui les implémente.

## 1. Les niveaux

| Niveau | Outil | Ce qu'on teste | Quand |
|---|---|---|---|
| Unitaire (domaine) | JUnit 5 + AssertJ, `Clock` fixe | RG-TYP, RG-RET, RG-DEP, RG-CTL, RG-ABS, RG-HOR-03, RG-COR-04, RG-MOI, RG-CON, code QR (vecteurs RFC 4226/6238), distance GPS, appartenance IP | À chaque modification ; doit tourner en moins de 30 s |
| Module | Spring Modulith `@ApplicationModuleTest` + Testcontainers PostgreSQL | Chaque module isolé, ses événements, ses requêtes | À chaque build |
| Architecture | `ModularityTests` (Modulith) + ArchUnit | Frontières entre modules ; interdiction de `Instant.now()` hors `Clock` ; aucune classe `internal` utilisée ailleurs | À chaque build |
| Intégration HTTP | `@SpringBootTest` + MockMvc + Testcontainers | Routes, sécurité, **matrice des droits** (chaque route × chaque rôle), CSRF, en-têtes | À chaque build |
| Base de données | Tests Testcontainers dédiés | Droits SQL (DELETE interdit), déclencheur anti-modification, chaîne du journal | À chaque build |
| Écrans | Vitest + Testing Library | Composants, formulaires, messages d'erreur | À chaque build |
| Bout en bout | Playwright + authentificateur virtuel WebAuthn | Parcours complets (liste ci-dessous) | Sur chaque demande de fusion |
| Borne | Playwright, user-agent Android 7 | QR qui change toutes les 20 s, code accepté par le serveur, mode hors connexion | Sur chaque demande de fusion touchant la borne |
| Sécurité dynamique | OWASP ZAP baseline | Failles web courantes | Avant le pilote, avant la production |
| Recette manuelle | Liste `docs/recette/phase-N.md` | Vrais téléphones (Android ancien, Android récent, iPhone) et vraie borne | Fin de chaque phase |

## 2. Couverture minimale

- Packages de règles de gestion : **90 %** des lignes et 100 % des critères d'acceptation de 02-SPECIFICATIONS.
- Ensemble du backend : 75 %.
- Le build échoue sous ces seuils (JaCoCo).

## 3. Parcours de bout en bout obligatoires

1. Activation par passkey, puis par PIN (téléphone sans passkey).
2. Arrivée à l'heure (07:58), arrivée dans la tolérance (08:20), arrivée en retard (08:41 → 11 min).
3. Code expiré (plus de 40 s) refusé ; anti-doublon (2 scans à 1 min d'écart).
4. Départ normal (17:06), départ entre 16:45 et 17:00 signalé, départ à 16:10 avec motif → `A_VERIFIER`. Premier pointage à 14:00 → question « arrivée ou départ ? » → « départ » → arrivée manquante, `A_VERIFIER`.
5. Pointage hors réseau sans GPS → `A_VERIFIER` ; avec GPS à 40 m → `VALIDE` ; IP du site en IPv6 → `VALIDE` sans GPS ; faux en-tête d'adresse IP envoyé par le téléphone → ignoré.
6. Pointage extérieur → validation par le RH → visible validé chez l'agent.
7. Ajout d'un pointage oublié et pointage assisté par le RH, avec motif.
8. Connexion admin : mot de passe seul refusé, mot de passe + passkey accepté.
9. Droits : un DG ne peut pas valider ; la compta ne voit que les états transmis ; un agent ne voit pas l'admin ; le RH voit l'état des bornes mais ne peut pas les modifier.
10. État mensuel : validation bloquée tant qu'un pointage est à traiter ; mois validé verrouillé ; export Excel conforme ; réouverture avec motif → version 2 de l'export, version 1 toujours consultable.
11. PIN : 10 PIN faux → jeton révoqué ; nouveau code d'activation remis par le RH → l'agent pointe à nouveau.
12. Borne : le flux n'affiche que des initiales et l'heure (« M.D. · Pointage reçu — 08:12 ») ; le lien d'installation ne sert qu'une fois.
13. Appareil partagé (EF-ACT-07) : un navigateur lié à l'agent A refuse l'activation de l'agent B ; un pointage avec la passkey de B depuis ce navigateur → `A_VERIFIER` « appareil partagé », même à l'extérieur un jour de mission ; pointage après effacement des cookies → `A_VERIFIER` « appareil non reconnu ».
14. Jour férié déclaré à 10:00 avec motif : départ à 10:30 sans motif ni signalement ; le mois se valide sans traiter ces pointages ; retrait du jour férié avec motif tracé dans le journal.

## 4. Outils de test

- **Heure** : en tests unitaires, `Clock.fixed(...)`. En bout en bout, profil `e2e` avec un point d'entrée qui fixe l'heure (désactivé dans tout autre profil, test qui le vérifie).
- **Passkeys** : authentificateur virtuel Chrome via CDP (`WebAuthn.enable`, `WebAuthn.addVirtualAuthenticator` avec `protocol: "ctap2"`, `transport: "internal"`, `hasResidentKey: true`, `hasUserVerification: true`, `isUserVerified: true`), dans `e2e/helpers/authentificateur.ts`.
- **Code QR** : calculé dans les tests avec le secret du point de pointage du jeu de données de test.
- **Données** : jeu de données `seed` identique pour tous les tests ; base remise à zéro avant chaque suite.
