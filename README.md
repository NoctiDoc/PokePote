# PokéPote — Édition Échanges Amis (v7 · Phase 3)

## Mise à jour depuis la Phase 2 (1 minute)
1. Ouvre Supabase **SQL Editor**, colle et exécute `supabase_phase3_trades.sql` (ou ré-exécute `supabase_schema.sql`, 100 % idempotent).
2. Remplace `index.html` et `sw.js` dans ton dépôt GitHub Pages (**garde ton `config.js` qui contient déjà ton `url` et ta clé `anonKey` !**).

## Nouveautés v7 — Phase 3
- **Onglet Échanges (5e onglet)** avec pastille de notification en direct des offres reçues.
- **Règle stricte à rareté égale** validée côté serveur : Commune ↔ Commune, Peu commune ↔ Peu commune, Rare Holo ↔ Rare Holo, Gold Foil ↔ Gold Foil.
- **Assistant intelligent en 3 étapes** : repère automatiquement quels potes ont tes cartes manquantes en doublon (`Matchs utiles`), filtre tes propositions sur la rareté exacte et protège tes exemplaires uniques par défaut (toggle *Doublons uniquement ×2+*).
- **Transaction Postgres atomique & anti-deadlock** : verrouillage ordonné des 2 comptes (`ORDER BY id ASC FOR UPDATE`), vérification stricte `count - gold >= 1` pour les cartes classiques, mise à jour automatique du Deck Perso si une carte jouée est cédée, et **+10 XP** par échange validé.
