"""Measure a prediction against w035's labels, separately on the regions the
model trained on and on the regions hidden from it (if any).

Usage: python lesson_eval.py <prediction.tif> [label-folder]
Run from Claude's side (needs the zarr module, which the Mac environment lacks).
"""
import json, os, sys
import numpy as np, zarr
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
pred = np.asarray(Image.open(sys.argv[1]).convert("L"), dtype=np.float32) / 255
base = sys.argv[2] if len(sys.argv) > 2 else "."
full = os.path.join(base, "w035")
lab = np.asarray(zarr.open(os.path.join(full, "w035_inklabels.zarr"), "r")["0"][:]).max(0) > 0
sup = np.asarray(zarr.open(os.path.join(full, "w035_supervision_mask.zarr"), "r")["0"][:]).max(0) > 0
hold = np.zeros_like(sup)
hj = os.path.join(base, "w035h", "holdout.json")
if os.path.exists(hj):
    for r in json.load(open(hj))["held_out"]: hold[r["y0"]:r["y1"], r["x0"]:r["x1"]] = True
def line(name, region):
    ink, blank = pred[lab & sup & region], pred[~lab & sup & region]
    if not len(ink): return
    thr = (pred > 0.5) & sup & region
    found = (thr & lab).sum() / max((lab & sup & region).sum(), 1)
    right = (thr & lab).sum() / max(thr.sum(), 1)
    print(f"{name:22s} on ink {ink.mean():.3f} | on blank {blank.mean():.3f} | gap {ink.mean()-blank.mean():+.3f} | finds {found*100:3.0f}% of ink | {right*100:3.0f}% of its marks are ink")
line("all labelled regions", np.ones_like(sup))
if hold.any():
    line("regions trained on", ~hold); line("regions held out", hold)
