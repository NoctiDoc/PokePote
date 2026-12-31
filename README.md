# PokéPote — Édition Collector (v4 Finale · Phases 1 à 4)

Jeu de cartes à collectionner et de combat 100 % autonome (HTML/CSS/JS vanilla, zéro dépendance, zéro emoji) inspiré de Pokémon TCG Pocket : **36 PokéPotes** (12 lignées évolutives complètes) et **8 cartes Dresseur & Stade** (*L'O'Donnell's Caen* et *Le 32*).

## Synthèse des 4 Phases livrées
- **Phase 1 — Arène & Ergonomie** : grille 2 colonnes desktop (`>= 960px`) / compacte mobile portrait, jeu en 2 temps sur les Dresseurs/Stades, dégâts projetés en direct (`×2` Faiblesse, Résistance, Bouclier, Stade), validation stricte des lignées dans le Deck Builder.
- **Phase 2 — Règles TCG Pocket & IA Tactique** : pile ou face d'initiative, Tour 1 sans attaque ni énergie, Checkup entre-tours complet (Poison, Brûlure + pièce, Sommeil + réveil), cycles de vie stricts des statuts défensifs (`shield`/`immune`/`anchor`), choix manuel sur K.O. / *L'O'Donnell's* / `snipeBench`, Double K.O. / Égalité et **IA déterministe à score** sur 3 niveaux (*Détente*, *Tactique*, *Boss du 32*).
- **Phase 3 — VFX 60 FPS, Cinématiques & WebAudio** : 8 signatures élémentaires Canvas 2D (éclairs ramifiés, flammes, bulles toxiques, ondes Psy, onde sismique, taillades acier, feuilles, triple griffe d'ombre), hit-stop, bannières cinématiques non-bloquantes et synthèse WebAudio enrichie.
- **Phase 4 — Équilibrage, Rejouabilité & Packaging** : 44 cartes WebP 540×752 vérifiées, courbe d'énergie Niveau 1/2 équilibrée, **6e deck préconstruit (*Nuit Blanche* : Benoît + Romain)** couvrant les 12/12 lignées, **10 Défis/Succès réclamables** (Boosters/Points/XP), **Historique des 20 derniers duels** et double packaging synchronisé (`pokepote-github-v4-p4.zip` + `pokepote-autonome-v4-p4.html`).

## Déploiement
- **En local (sans serveur)** : double-clique directement sur `pokepote-autonome-v4-p4.html`.
- **GitHub Pages / Netlify / PWA iPhone** : extrais le contenu de `pokepote/` depuis `pokepote-github-v4-p4.zip` à la racine du dépôt (cache Service Worker `pokepote-v4-p4`).
