# PokéPote — Édition Studio Pro Complète (v6 · Phases A + B + C)

Jeu de cartes TCG collector 100 % autonome (HTML/CSS/JS vanilla, zéro dépendance, zéro emoji, optimisé iPhone PWA & Desktop).

## Nouveautés v6 — Phase C (Finale Studio Pro)
- **Vols Physiques de Cartes 3D (`VFX.flyCard`)** : trajectoires de Bézier GPU avec arc d'élévation, traînée de diamants et bruitage d'air WebAudio (`AUDIO.cardWhoosh`) pour chaque action de plateau :
  - Pioche **Deck → Main** (avec retournement 3D en plein vol),
  - Pose **Main → Banc** (joueur & IA) avec amorti d'atterrissage,
  - Lancement des **Dresseurs & Stades** au centre du tapis,
  - Échange physique croisé sur **Retraite**,
  - **K.O. en éclats incandescents (`VFX.shatterCard`)** : fracturation réelle de la carte K.O. en 12 fragments 3D brûlants + son de bris cristallin.
- **Pilier d'Évolution Volumétrique (`VFX.evoPillar`)** : colonne lumineuse verticale de la couleur du type, anneaux d'énergie ascendants, pluie de diamants montants, flash d'ascension sur le slot et crescendo harmonique WebAudio renforcé au Niveau 2.
- **Ambiance Live Canvas (`#ambient-canvas`)** : fond atmosphérique réactif en temps réel selon le **Stade actif** (*L'O'Donnell's* en bulles ambrées & brume émeraude ; *Le 32* en faisceaux laser doux & bokeh néon) ou le **type du PokéPote Actif** (braises Feu, étincelles Électrik, bulles Poison, spores Plante, orbes Psy, éclats Acier, etc.).

## Déploiement
- **En local** : double-clique sur `pokepote-autonome-v6-c.html`.
- **GitHub Pages / Netlify / iPhone PWA** : extrais `pokepote/` depuis `pokepote-github-v6-c.zip` (Service Worker `pokepote-v6-c`).
