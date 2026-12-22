"""Pick starting points on the rim of named patches, for an aimed scout (scout-near.sh).

Usage: python near_seeds.py <segments-dir> <used-seeds.txt> <count> <patch-name> [<patch-name> ...]

Each named patch is a tifxyz folder in <segments-dir>. For 16 directions from the middle of its
grid this walks outward to the last valid node and steps 4 nodes back in, so every candidate is a
point the tracer itself placed on the sheet. Candidates are then chosen farthest-first from every
point used before and from the centres of the named patches, never closer than MIN_GAP. Prints
"x y z" lines (whole voxels) and appends them to <used-seeds.txt>.
"""
import os, sys
import numpy as np
from PIL import Image

segs, used_path, count = sys.argv[1], sys.argv[2], int(sys.argv[3]); names = sys.argv[4:]
MIN_GAP = 400.0      # voxels, about 3.7 mm at 9.36 um
taken, cands = [], []
if os.path.exists(used_path):
    for line in open(used_path):
        p = line.split()
        if len(p) == 3: taken.append([float(v) for v in p])
for name in names:
    d = os.path.join(segs, name)
    try: X, Y, Z = [np.asarray(Image.open(os.path.join(d, c + ".tif")), dtype=np.float64) for c in "xyz"]
    except Exception: continue
    ok = X > 0
    if ok.sum() < 500: continue
    P = np.stack([X, Y, Z], -1); h, w = ok.shape; cy, cx = h // 2, w // 2
    if ok[cy, cx]: taken.append(P[cy, cx].tolist())
    for ang in np.linspace(0, 2 * np.pi, 16, endpoint=False):
        last = None
        for r in range(8, max(h, w)):
            y, x = int(round(cy + r * np.sin(ang))), int(round(cx + r * np.cos(ang)))
            if not (0 <= y < h and 0 <= x < w) or not ok[y, x]: break
            last = r
        if last and last >= 25:
            r = last - 4; y, x = int(round(cy + r * np.sin(ang))), int(round(cx + r * np.cos(ang)))
            if ok[y, x]: cands.append(P[y, x])
if not cands or count <= 0: sys.exit(0)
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
        line = f"{p[0]:.0f} {p[1]:.0f} {p[2]:.0f}"; fh.write(line + "\n"); print(line)
