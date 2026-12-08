"""Pick starting points for new patches next to patches already known to be smooth.

Usage: python next_seeds.py <segments-dir> <quality.csv> <used-seeds.txt> <count>

Random starting points land on a clean sheet only about 1 time in 10. Smooth
patches cluster in the same regions of the scroll, so a point on the edge of a
smooth patch is a much better place to start the next one. This prints up to
<count> lines "x y z": edge points of smooth patches, chosen as far as possible
from every existing smooth patch centre and from every point used before.
Chosen points are appended to <used-seeds.txt> so they are never reused.
"""
import csv, json, os, sys
import numpy as np
from PIL import Image

segs, qpath, used_path, count = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
MIN_GAP = 500.0      # voxels (about 4.7 mm): closest a new start may be to a known centre or used point
if count <= 0 or not os.path.exists(qpath): sys.exit(0)
smooth = [r["patch"] for r in csv.DictReader(open(qpath)) if r.get("smooth") == "1"]
taken, cands = [], []
if os.path.exists(used_path):
    for line in open(used_path):
        p = line.split()
        if len(p) == 3: taken.append([float(v) for v in p])
for name in smooth:
    d = os.path.join(segs, name)
    try:
        X, Y, Z = [np.asarray(Image.open(os.path.join(d, c + ".tif")), dtype=np.float64) for c in "xyz"]
    except Exception: continue
    ok = X > 0
    if ok.sum() < 500: continue
    P = np.stack([X, Y, Z], -1)
    try: centre = json.load(open(os.path.join(d, "meta.json")))["seed"]
    except Exception: centre = P[ok].mean(0).tolist()
    taken.append([float(v) for v in centre])
    h, w = ok.shape; cy, cx = h // 2, w // 2
    for ang in np.linspace(0, 2 * np.pi, 16, endpoint=False):
        # walk outward from the middle of the grid and keep the last valid point, pulled in a little from the rim
        last = None
        for r in range(8, max(h, w)):
            y, x = int(round(cy + r * np.sin(ang))), int(round(cx + r * np.cos(ang)))
            if not (0 <= y < h and 0 <= x < w) or not ok[y, x]: break
            last = (y, x, r)
        if last and last[2] >= 25:
            r = last[2] - 4
            y, x = int(round(cy + r * np.sin(ang))), int(round(cx + r * np.cos(ang)))
            if ok[y, x]: cands.append(P[y, x])
if not cands: sys.exit(0)
C = np.array(cands); T = np.array(taken) if taken else np.zeros((0, 3))
gap = np.full(len(C), np.inf)
for i in range(0, len(T), 256):
    gap = np.minimum(gap, np.linalg.norm(C[:, None, :] - T[None, i:i + 256, :], axis=-1).min(1))
picks = []
for _ in range(count):
    i = int(np.argmax(gap))
    if gap[i] < MIN_GAP: break
    picks.append(C[i]); gap = np.minimum(gap, np.linalg.norm(C - C[i], axis=-1))
with open(used_path, "a") as fh:
    for p in picks:
        line = f"{p[0]:.1f} {p[1]:.1f} {p[2]:.1f}"; fh.write(line + "\n"); print(line)
