"""
optimiser_images.py — Optimise les nouvelles cartes PokéPote en WebP 540x752 uniformes.
Usage :
  1. Dépose tes images brutes (.jpg, .jpeg, .png, .webp) dans un dossier cards_brutes/
  2. Lance : python optimiser_images.py
  3. Les cartes recadrées/compressées sont écrites dans cards/<nom>.webp
Requiert : pip install pillow numpy
"""
from pathlib import Path
import sys
import numpy as np
from PIL import Image

SRC_DIR = Path("cards_brutes")
OUT_DIR = Path("cards")
TARGET_W, TARGET_H = 540, 752
QUALITY = 82

def crop_yellow_card(im: Image.Image) -> Image.Image:
    im = im.convert("RGB")
    arr = np.array(im)
    h, w, _ = arr.shape
    mid_y = arr[int(h * 0.2):int(h * 0.8), :, :]
    yellow_x = (
        (mid_y[:, :, 0] > 180)
        & (mid_y[:, :, 1] > 150)
        & (mid_y[:, :, 2] < 130)
        & ((mid_y[:, :, 0].astype(int) - mid_y[:, :, 2].astype(int)) > 70)
    ).mean(axis=0)
    cols = np.where(yellow_x > 0.5)[0]
    x0, x1 = (int(cols[0]) + 4, int(cols[-1]) - 3) if len(cols) > 100 else (0, w)

    mid_x = arr[:, int(w * 0.2):int(w * 0.8), :]
    yellow_y = (
        (mid_x[:, :, 0] > 180)
        & (mid_x[:, :, 1] > 150)
        & (mid_x[:, :, 2] < 130)
        & ((mid_x[:, :, 0].astype(int) - mid_x[:, :, 2].astype(int)) > 70)
    ).mean(axis=1)
    rows = np.where(yellow_y > 0.5)[0]
    y0, y1 = (int(rows[0]) + 4, int(rows[-1]) - 3) if len(rows) > 100 else (0, h)

    target_ratio = TARGET_W / TARGET_H
    cw, ch = x1 - x0, y1 - y0
    if cw / ch > target_ratio:
        new_cw = int(round(ch * target_ratio))
        dx = (cw - new_cw) // 2
        x0, x1 = x0 + dx, x0 + dx + new_cw
    elif cw / ch < target_ratio:
        new_ch = int(round(cw / target_ratio))
        dy = (ch - new_ch) // 2
        y0, y1 = y0 + dy, y0 + dy + new_ch

    return im.crop((x0, y0, x1, y1)).resize((TARGET_W, TARGET_H), Image.Resampling.LANCZOS)

def main():
    if not SRC_DIR.exists():
        SRC_DIR.mkdir(parents=True)
        print("Dossier cards_brutes/ créé. Dépose tes images dedans puis relance ce script.")
        return
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    exts = {".jpg", ".jpeg", ".png", ".webp"}
    files = [p for p in sorted(SRC_DIR.iterdir()) if p.suffix.lower() in exts]
    if not files:
        print("Aucune image trouvée dans cards_brutes/.")
        return
    for p in files:
        out_name = p.stem.lower().replace(" ", "-") + ".webp"
        out_path = OUT_DIR / out_name
        with Image.open(p) as im:
            result = crop_yellow_card(im)
            result.save(out_path, "WEBP", quality=QUALITY, method=6)
        print(f"OK  {p.name} -> {out_path} ({out_path.stat().st_size/1024:.1f} Ko)")

if __name__ == "__main__":
    main()
