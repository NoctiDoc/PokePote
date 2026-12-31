# PokéPote — Édition Collector (v5 · iPhone, Pièce 3D & Playmat)

Jeu de cartes à collectionner et de combat 100 % autonome (HTML/CSS/JS vanilla, zéro dépendance, zéro emoji) : **36 PokéPotes** (12 lignées complètes), **8 cartes Dresseur & Stade** (*L'O'Donnell's Caen* et *Le 32*) et **6 decks préconstruits**.

## Nouveautés v5 (Refonte iPhone & Objets Physiques)
- **Correctifs iPhone & PWA plein écran** : `topbar` compatible Dynamic Island, duel plein écran `100dvh` sans scroll sur mobile (barre compacte + tiroir Journal), main en éventail sans rognage, champs de saisie en `16px` (zéro auto-zoom Safari), cibles tactiles ≥ 44 px, modales Bottom-Sheet iOS glissables vers le bas, zéro `confirm()` natif, garde-fou paysage et coupe GPU `backdrop-filter` pendant les animations.
- **Vraie Pièce 3D métallique gravée** : épaisseur réelle en 10 tranches crantées, faces SVG gravées, ombre dynamique, geste **Flick vers le haut** (ou tap), claquement métallique WebAudio `< 15 ms` et **4 skins déblocables** (*Or Collector*, *Jeton du 32*, *Pinte O'Donnell's*, *Casque Métal*).
- **Objets physiques & Playmat** : tapis néoprène texturé avec zones sérigraphiées et changement d'ambiance sur Stade actif, orbes d'Énergie 3D bombés, dos de carte Collector vectoriel, pile de Deck 3D et pile de Défausse cliquable.
- **Gestes tactiles** : **Drag & Drop au pouce** (Base → Banc, Évolution → Pré-évolution, Énergie → PokéPote) et **Appui long (350 ms)** pour zoom instantané sur n'importe quelle carte.

## Déploiement
- **En local (sans serveur)** : double-clique sur `pokepote-autonome-v5.html`.
- **GitHub Pages / Netlify / PWA iPhone** : extrais `pokepote/` depuis `pokepote-github-v5.zip` à la racine du dépôt (Service Worker `pokepote-v5`).
