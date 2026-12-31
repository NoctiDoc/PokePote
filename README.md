# PokéPote — Édition Cloud Amis (v7 · Phase 2)

## Mise en place du serveur Supabase (5 minutes, 100 % gratuit)
1. Crée un compte gratuit sur **https://supabase.com** puis clique sur **New project** (région Europe `eu-west-3` Paris).
2. Ouvre **SQL Editor**, colle tout le contenu de `supabase_schema.sql` et clique sur **Run**.
3. Ouvre **Authentication → Providers → Email** et décoche **Confirm email** (création de compte instantanée pour les amis).
4. Ouvre **Project Settings → API** et copie **Project URL** + **anon public key** dans `pokepote/config.js`.
5. Déploie `pokepote/` sur **GitHub Pages**.

## Nouveautés v7 — Phase 2
- **Comptes individuels (Email + Mot de passe + Pseudo unique)** synchronisés sur iPhone et PC (client Supabase 100 % vanilla `fetch()`, zéro dépendance externe).
- **Coffre Cloud anti-triche (`SECURITY DEFINER` RPC)** : ouverture des boosters, timer gratuit 4h (horloge serveur), forge en Points Booster, validation des decks possédés, défis (39 PokéPotes) et plafond **5 boosters/jour vs IA** vérifiés sur Postgres.
- **Classement du Groupe** dans l'onglet **Profil**.
- **Mode Hors-Ligne conservé** + configuration serveur testable directement depuis `pokepote-autonome-v7-p2.html`.
