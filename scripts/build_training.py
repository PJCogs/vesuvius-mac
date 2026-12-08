"""Add "training pages" to the patch viewer: labelled segments of PHerc. 0139
where the positions of real letters are known, so the eye can be calibrated on
real ink before hunting on an unread scroll.

Usage: python build_training.py <vesuvius-data-dir> <viewer-dir> [segment ...]
For each segment (default w035 w039 w040 w041) writes viewer/data/train_<seg>/
with one JPEG per depth layer of the labelled area, the known-ink labels as a
filled image and as outlines, and (when available) the published model's output.
Needs the zarr module, so it runs from Claude's side.
"""
import json, os, sys
import numpy as np, zarr
from PIL import Image, ImageFilter
Image.MAX_IMAGE_PIXELS = None
data, out = sys.argv[1], sys.argv[2]
segs = sys.argv[3:] or ["w035", "w039", "w040", "w041"]
LAB = os.path.join(data, "train/ink_9um/labels/native9-scrollprizeorg-21slices")
for s in segs:
    lab = np.asarray(zarr.open(os.path.join(LAB, s, f"{s}_inklabels.zarr"), "r")["0"][:]).max(0) > 0
    sup = np.asarray(zarr.open(os.path.join(LAB, s, f"{s}_supervision_mask.zarr"), "r")["0"][:]).max(0) > 0
    vol = zarr.open(os.path.join(data, f"ink-dataset/pherc0139/{s}/{s}_9um.zarr"), "r")["0"]
    H, W = min(lab.shape[0], vol.shape[1]), min(lab.shape[1], vol.shape[2])
    ys, xs = np.where(sup[:H, :W]); m = 200
    y0, y1, x0, x1 = max(0, ys.min() - m), min(H, ys.max() + m), max(0, xs.min() - m), min(W, xs.max() + m)
    d = os.path.join(out, "data", "train_" + s); os.makedirs(d, exist_ok=True)
    V = np.asarray(vol[:, y0:y1, x0:x1]); mid = V[V.shape[0] // 2]; p = mid[mid > 0]
    lo, hi = (np.percentile(p, [1, 99]) if p.size else (0, 255))
    lut = (np.clip((np.arange(256) - lo) / max(hi - lo, 1), 0, 1) * 255).astype(np.uint8)
    for k in range(V.shape[0]):
        Image.fromarray(lut[V[k]]).save(os.path.join(d, f"L{k:02d}.jpg"), quality=80)
    Image.fromarray(lut[mid]).resize((160, 160)).save(os.path.join(d, "thumb.jpg"), quality=75)
    ink = (lab & sup)[y0:y1, x0:x1]; region = sup[y0:y1, x0:x1]
    fill = Image.fromarray((ink * 255).astype(np.uint8))
    fill.save(os.path.join(d, "labels_fill.jpg"), quality=85)
    def edge(mask, width):
        im = Image.fromarray((mask * 255).astype(np.uint8))
        return np.asarray(im.filter(ImageFilter.MaxFilter(2 * width + 1)), dtype=np.int16) - np.asarray(im.filter(ImageFilter.MinFilter(3)), dtype=np.int16)
    outline = np.clip(edge(ink, 4) + edge(region, 2) // 3, 0, 255).astype(np.uint8)   # letters bright, labelled-area border faint
    Image.fromarray(outline).save(os.path.join(d, "labels_outline.jpg"), quality=85)
    inks = ["labels_fill", "labels_outline"]
    pred = os.path.join(data, "predictions", f"{s}_full_mps.tif")
    if os.path.exists(pred):
        a = np.asarray(Image.open(pred).convert("L"), dtype=np.float32)[y0:y1, x0:x1]
        Image.fromarray(np.clip((a - 64) * 2, 0, 255).astype(np.uint8)).save(os.path.join(d, "ink_fwd.jpg"), quality=80); inks.append("ink_fwd")
    json.dump({"name": "train_" + s, "training": True, "title": f"Training: {s} (PHerc. 0139)", "layers": int(V.shape[0]),
               "width": int(x1 - x0), "height": int(y1 - y0), "bend": 0.0, "papyrus": 1.0, "label_layer": 14,
               "ink_share": round(float(ink.sum() / max(region.sum(), 1)), 3), "inks": sorted(inks)}, open(os.path.join(d, "meta.json"), "w"))
    print(s, "->", (y1 - y0, x1 - x0), "ink is", round(float(ink.sum() / max(region.sum(), 1)) * 100), "% of the labelled area;", "model output" if "ink_fwd" in inks else "no model output")
