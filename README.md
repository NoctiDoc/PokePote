# PokéPote — Édition Collector (v4 · Phase 2)

Jeu de cartes à collectionner et de combat inspiré de Pokémon TCG Pocket : **36 PokéPotes** (12 lignées complètes) et **8 cartes Dresseur & Stade** (*L'O'Donnell's Caen* et *Le 32*).

## Nouveautés Phase 2
- **Machine à états TCG Pocket complète** : phases explicites, annulation sécurisée anti-deadlock (`matchId`), **Checkup entre-tours** sur les deux Actifs (Poison `-10`, Brûlure `-20` + pièce, Sommeil + pièce de réveil), gestion stricte des durées de statuts (`shield`/`immune`/`anchor` au début du tour suivant ; `paralyzed`/`locked`/`tookHitLast` en fin de tour), et gestion du **Double K.O. / Égalité**.
- **IA tactique déterministe à score + 3 niveaux** (*Détente*, *Tactique*, *Boss du 32*) : évalue les K.O. immédiats (×2 Faiblesse), évite le gâchis d'overkill, attache l'Énergie sur le Banc si l'Actif va tomber, bat en retraite (avec *Uber de Retour*), joue *Videur du 32*, *Tournée Générale*, *L'O'Donnell's* au bon moment et choisit intelligemment ses remplaçants/cibles de snipe.
- **Ergonomie tactique** : aperçu de la **prochaine Énergie** dans la Zone Énergie, rappel **Faiblesse ×2 / Résistance** sur l'Actif adverse, choix manuel de la carte défaussée pour *L'O'Donnell's* et de la cible Banc pour `snipeBench` (Alexcasko).
- **Mécaniques étendues prêtes** : support natif du transfert de dégâts (`transferDmg`) et des attaques multi-pièces / double frappe (`doubleHit` / `multiCoin`).

## Déploiement GitHub Pages / Netlify
1. Extrais le contenu du dossier `pokepote/` directement à la racine de ton dépôt GitHub (ou glisse-dépose sur `app.netlify.com/drop`).
2. Sur iPhone PWA, ferme puis rouvre l'application une fois après la mise à jour pour activer le cache `pokepote-v4-p2`.
