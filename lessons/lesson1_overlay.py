"""Draw w035's ink labels and supervision mask over the scan data.

Left: one slice of the surface volume (what the model is given).
Middle: the same slice with the ink labels in red and the supervision mask
        outlined in green (what the model is told is the right answer, and
        where that answer can be trusted).
Right: the published model's prediction, if we have it.
"""
import os, sys
import numpy as np, zarr
from PIL import Image

seg, out = sys.argv[1], sys.argv[2]

def level0(path):
    node = zarr.open(path, mode="r")
    if hasattr(node, "shape"): return node
    for key in ("0", "s0"):
        if key in node: return node[key]
    return node[sorted(node.array_keys())[0]]

def describe(name, a): print(f"{name}: shape={a.shape} dtype={a.dtype}")

vol = level0(os.environ.get("SURFACE_VOLUME") or os.path.join(seg, "surface-volume.zarr")); describe("surface volume", vol)
lab = level0(os.path.join(seg, "w035_inklabels.zarr")); describe("ink labels", lab)
sup = level0(os.path.join(seg, "w035_supervision_mask.zarr")); describe("supervision mask", sup)

img = np.asarray(vol[vol.shape[0] // 2]).astype(np.float32)
lo, hi = np.percentile(img[img > 0], [1, 99]); img = np.clip((img - lo) / (hi - lo), 0, 1)
flat = lambda a: np.asarray(a[:]).max(axis=0) if a.ndim == 3 else np.asarray(a[:])
ink, mask = flat(lab) > 0, flat(sup) > 0
h, w = min(img.shape[0], ink.shape[0]), min(img.shape[1], ink.shape[1])
img, ink, mask = img[:h, :w], ink[:h, :w], mask[:h, :w]
print(f"labelled as ink: {ink.mean()*100:.2f}% of the segment; inside the supervision mask: {mask.mean()*100:.2f}%")
print(f"of the supervised area, ink is {(ink & mask).sum() / max(mask.sum(), 1) * 100:.1f}%")

gray = np.stack([img] * 3, axis=-1)
over = gray.copy()
over[mask] = over[mask] * 0.7 + np.array([0.0, 0.3, 0.0])
over[ink] = over[ink] * 0.3 + np.array([0.7, 0.0, 0.0])
panels = [gray, over]
pred = os.path.expanduser("~/Projects/vesuvius-data/predictions/w035_full_mps.tif")
if os.path.exists(pred):
    p = np.asarray(Image.open(pred).convert("L"), dtype=np.float32)[:h, :w]
    p = np.clip((p - 64) * 2, 0, 255) / 255; panels.append(np.stack([p] * 3, axis=-1))
tiles = []
for a in panels:
    im = Image.fromarray((a * 255).astype(np.uint8)); im.thumbnail((1400, 1600)); tiles.append(im)
sheet = Image.new("RGB", (sum(t.width for t in tiles) + 10 * (len(tiles) - 1), max(t.height for t in tiles)))
x = 0
for t in tiles: sheet.paste(t, (x, 0)); x += t.width + 10
sheet.save(out, quality=88); print("saved", out)
