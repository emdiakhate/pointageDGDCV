# ADR-0001 · Monolithe modulaire Spring Boot, écrans React servis par la même application

- Statut : acceptée
- Date : 2026-12-17

## Contexte
Application sensible pour une administration publique, maintenue sur plusieurs années par le service informatique de la DGCV, réutilisable par d'autres institutions, hébergée en production au Sénégal sur un serveur classique. Le code est écrit par Claude Code. Le propriétaire du produit ne code pas sur ce projet, mais il est développeur Java/Spring senior : il relit lui-même les parties sensibles (sécurité, règles de pointage, migrations) ; le reste repose sur les relecteurs automatiques (sous-agents de relecture, intégration continue, CodeQL). Volume modeste (150 agents, puis environ 2000 agents de terrain).

## Décision
- Serveur : **Java 25, Spring Boot 4.2, Spring Security 7.2, Spring Modulith 2.2, PostgreSQL**, organisé en modules métier dont les frontières sont vérifiées automatiquement.
- Écrans : **React + TypeScript**, compilés et servis par la même application (même origine, pas de CORS, configuration des passkeys simplifiée).
- Livraison : **une seule image Docker**, identique du poste local à la production.

## Options écartées
- **Next.js sur Vercel** : excellent pour un prototype, mais dépendance à une plateforme étrangère alors que la production doit être hébergée au Sénégal ; le propriétaire relit moins facilement du TypeScript serveur.
- **Microservices** : complexité d'exploitation injustifiée pour ce volume et cette équipe.
- **Spring Boot + écrans en Thymeleaf** : parcours mobile moins fluide, PWA plus difficile.

## Conséquences
- Sécurité robuste et éprouvée (passkeys et double authentification intégrées à Spring Security 7).
- Le propriétaire peut relire lui-même le code serveur des parties sensibles, écrit dans le langage qu'il maîtrise (Java/Spring). Les écrans (TypeScript) reposent davantage sur les relecteurs automatiques.
- Deux langages (Java, TypeScript) à maintenir, mais une seule application à déployer.
- Spring Boot 4.2 est supporté jusqu'à fin 2027 : prévoir la montée vers la version suivante dans la maintenance annuelle.
