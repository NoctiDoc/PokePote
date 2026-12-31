# PokéPote — Édition Complète Multi-Amis (v7 · Phase 4 Finale)

## Mise à jour depuis la Phase 3 (1 minute)
1. Ouvre Supabase **SQL Editor**, colle et exécute `supabase_phase4_pvp.sql` (ou ré-exécute `supabase_schema.sql`, 100 % idempotent).
2. Remplace `index.html` et `sw.js` dans ton dépôt GitHub Pages (**garde ton `config.js` actuel qui contient déjà ton `url` et ta clé `anonKey` !**).

## Nouveautés v7 — Phase 4 (Combats PvP 1v1 en direct)
- **Onglet Combat → Amis PvP** : crée un salon à code **4 caractères** ou rejoins un ami en un clic depuis la liste des salons ouverts.
- **Moteur Lockstep 100 % Déterministe** : graine PRNG serveur (`mulberry32`) synchronisant les pioches, lancers de pièce 3D, énergies et défausses aléatoires à l'identique sur iPhone et PC, avec reprise automatique en cas de veille/changement d'app sur iOS.
- **Règles PvP complètes & anti-deadlock** : remplacement manuel des deux côtés (y compris double K.O. simultané), ciblage banc (`snipeBench`) synchronisé, abandon propre et vérification serveur des decks possédés.
- **Récompenses PvP anti-farm** : victoire = **+1 Booster** (plafond 3/jour UTC sur duels >= 2 tours) + **+15 pts** + **+40 XP**, historique dédié avec badge `PvP Amis`.
