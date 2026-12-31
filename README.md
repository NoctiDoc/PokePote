# PokéPote — Édition Collector (v4 · Phase 3)

Jeu de cartes à collectionner et de combat inspiré de Pokémon TCG Pocket : **36 PokéPotes** (12 lignées complètes) et **8 cartes Dresseur & Stade** (*L'O'Donnell's Caen* et *Le 32*).

## Nouveautés Phase 3
- **Signatures VFX Canvas 2D 60 FPS par type** : éclairs ramifiés (`Électrik`), flammes montantes (`Feu`), bulles toxiques éclatantes (`Poison`), ondes sinusoïdales (`Psy`), onde de choc & traits radiaux (`Combat`), taillades & éclats acier (`Métal`), feuilles tourbillonnantes & spores (`Plante`), triple griffe d'ombre (`Obscurité`).
- **Cinématiques & Game Feel** : micro **hit-stop** Canvas sur gros impacts (≥ 80 PV), Faiblesse ×2 et K.O. ; bannières cinématiques non-bloquantes (attaque, changement de tour, Stade, K.O.) ; badge critique flottant `×2 FAIBLESSE !` ; particules `+` de soin et étincelles sur la pièce 3D.
- **Synthèse WebAudio enrichie** : impacts distincts pour chaque type (cloche inharmonique Métal, triple griffe Obscurité, bulles Poison, arcs Électrik), accent critique `×2`, arpège de soin, résonance Stade, fanfare d'évolution, tension K.O., Face vs Pile différenciés, le tout respectant le bouton mute persistant et `prefers-reduced-motion`.

## Déploiement GitHub Pages / Netlify
1. Extrais le contenu du dossier `pokepote/` directement à la racine de ton dépôt GitHub (ou glisse-dépose sur `app.netlify.com/drop`).
2. Sur iPhone PWA, ferme puis rouvre l'application une fois après la mise à jour pour activer le cache `pokepote-v4-p3`.
