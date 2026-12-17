# ADR-0004 · Intégrité des pointages et journal d'audit chaîné

- Statut : acceptée
- Date : 2026-12-17

## Contexte
Les pointages peuvent entraîner des retenues sur salaire et des sanctions. Ils doivent être incontestables, y compris face à un administrateur malveillant.

## Décision
- Un pointage n'est jamais supprimé ni modifié dans ses faits ; seules des **décisions** tracées changent son statut.
- Dans PostgreSQL : pas de droit `DELETE` pour l'application sur les tables de preuve, déclencheur interdisant la modification des faits.
- **Journal d'audit chaîné** : chaque entrée contient le hash SHA-256 de la précédente ; vérification automatique chaque nuit.

## Conséquences
- Une correction est toujours visible et expliquée.
- Les erreurs de saisie ne s'effacent pas : il faut une décision d'annulation.
- Un accès direct à la base par un administrateur système reste possible, mais toute altération du journal devient détectable.
