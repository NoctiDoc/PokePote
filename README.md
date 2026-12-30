# PokéPote

Jeu de cartes à collectionner et d'arène inspiré de Pokémon TCG Pocket , avec les **24 cartes** des potes (8 lignées évolutives complètes) et **8 cartes Dresseur (3 Objets, 3 Supporters et 2 Stades : L'O'Donnell's Caen & Le 32)** du groupe, prêt pour **GitHub Pages** et installable sur iPhone / Android (PWA).

## Contenu du dossier

- `index.html` : application complète (Boosters, Collection/PotesDex, Combat contre IA, Atelier).
- `cards/` : les 32 vraies cartes optimisées en WebP (`540x752`, ~2,1 Mo au total).
- `icons/` : l'icône officielle **Couronne Holo** (`180`, `192`, `512` PNG + emblème WebP).
- `manifest.json` & `sw.js` : configuration PWA (installation plein écran + cache hors ligne).
- `optimiser_images.py` : script Python pour recadrer/compresser de nouvelles cartes (`cards_brutes/` -> `cards/`).
- `publier_github.ps1` : script PowerShell pour pousser les mises à jour sur GitHub en un clic.

## Mise en ligne sur GitHub Pages (4 étapes)

1. Crée un dépôt vide public nommé `pokepote` sur [github.com/new](https://github.com/new) (sans README ni `.gitignore`).
2. Extrais ce dossier sur ton PC (ex. `C:\Projets\pokepote`).
3. Clic droit sur `publier_github.ps1` -> **Exécuter avec PowerShell**, puis colle l'URL HTTPS de ton dépôt (ex. `https://github.com/tonpseudo/pokepote.git`).
4. Sur GitHub : **Settings → Pages → Build and deployment → Source: Deploy from a branch → `main` / `(root)` → Save**.

Ton jeu sera en ligne sous ~30 secondes à l'adresse :
`https://<tonpseudo>.github.io/pokepote/`

## Installer sur iPhone (écran d'accueil)

1. Ouvre l'URL dans **Safari**.
2. Touche **Partager → Sur l'écran d'accueil → Ajouter**.
3. L'icône **Couronne Holo** apparaît comme une vraie application plein écran.

## Ajouter une nouvelle carte plus tard

1. Dépose la nouvelle image dans `cards_brutes/` et lance `python optimiser_images.py`.
2. Ajoute la fiche correspondante dans le tableau `POKEPOTES` de `index.html`.
3. Incrémente `CACHE_NAME` dans `sw.js` (ex. `pokepote-v3-02`) puis relance `publier_github.ps1`.
