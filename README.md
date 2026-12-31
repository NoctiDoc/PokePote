# PokéPote — Édition Loyale (v7 · Phase 1)

Jeu de cartes TCG collector 100 % autonome (HTML/CSS/JS vanilla, zéro dépendance, zéro emoji, optimisé iPhone PWA & Desktop).

## Nouveautés v7 — Phase 1 (Assainissement, Audit & Julien « Mama »)
- **Mode 100 % Loyal (fin du God Mode)** : suppression du God Pack Démo, de l'import JSON falsifiable et des cartes custom hors-règles. Chaque deck personnel et chaque deck thématique requiert désormais de posséder réellement les cartes en collection, avec 1 **Escouade de Prêt** débutant toujours jouable.
- **Nouvelle lignée officielle #37–#39 — Julien « Mama » (Combat)** : *Mamapétrin* (Base), *Mamagalère* (Niv.1) et *Mamalégende* (Niv.2 Holo), plus le 7e deck thématique *Road-Trip & Bar*.
- **5 correctifs moteur & PWA** :
  1. `fx.discardOppHand` ajoute bien la carte défaussée dans la pile Défausse adverse.
  2. `defMon.status.immune` bloque aussi les statuts offensifs secondaires (Poison, Brûlure, Confusion, Paralysie, vol d'énergie, switch forcé).
  3. `fx.forceSwitchOpp` nettoie les états spéciaux actifs du PokéPote renvoyé sur le Banc.
  4. `fx.allPoison` n'empoisonne plus le Banc (zéro badge fantôme).
  5. `sw.js` (`pokepote-v7-p1`) passe `index.html` en *Network-First* et exclut le trafic cross-origin en prévision de Supabase (Phase 2).
- **Onglet Profil & Coffre** : réglage du pseudo dresseur prêt pour les comptes cloud (Phase 2), Pièce 3D Collector et taux de drop exacts synchronisés.

## Déploiement
- **En local** : double-clique sur `pokepote-autonome-v7-p1.html`.
- **GitHub Pages / Netlify / iPhone PWA** : extrais `pokepote/` depuis `pokepote-github-v7-p1.zip`.
