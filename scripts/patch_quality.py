"""Measure how smooth grown patches are, and say which ones are worth rendering.

Usage: python patch_quality.py <segments-dir> <quality.csv> <max-angle> [patch ...]
       (no patch names: every patch in <segments-dir> not yet in the csv)
       python patch_quality.py --list-smooth <quality.csv>

A patch is a grid of 3D points (x.tif, y.tif, z.tif). On a real papyrus sheet
the surface bends gently, so neighbouring grid cells face almost the same way.
A patch that cuts across many sheets is crumpled: neighbouring cells face very
different ways. The measure is the angle between neighbouring cell normals;
"p90_angle" is the angle that 90% of neighbours stay under. A patch passes when
p90_angle <= max-angle. Appends one row per patch to the csv and prints the
names of the patches that pass, one per line.
"""
import csv, os, sys
import numpy as np
from PIL import Image

COLS = ["patch", "median_angle", "p90_angle", "fold_fraction", "smooth"]

def read_csv(path):
    if not os.path.exists(path): return {}
    with open(path, newline="") as fh: return {r["patch"]: r for r in csv.DictReader(fh)}

def measure(seg_dir):
    X, Y, Z = [np.asarray(Image.open(os.path.join(seg_dir, c + ".tif")), dtype=np.float64) for c in "xyz"]
    P = np.stack([X, Y, Z], -1); ok = X > 0
    n = np.cross(P[1:, :-1] - P[:-1, :-1], P[:-1, 1:] - P[:-1, :-1])
    n /= np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9)
    okc = ok[1:, :-1] & ok[:-1, :-1] & ok[:-1, 1:]
    cos = (n[:, 1:] * n[:, :-1]).sum(-1); m = okc[:, 1:] & okc[:, :-1]
    if m.sum() < 100: return None
    ang = np.degrees(np.arccos(np.clip(cos[m], -1, 1)))
    return float(np.median(ang)), float(np.percentile(ang, 90)), float((ang > 90).mean())

if __name__ == "__main__":
    if sys.argv[1] == "--list-smooth":
        for name, r in read_csv(sys.argv[2]).items():
            if r.get("smooth") == "1": print(name)
        sys.exit(0)
    segs, out, max_angle = sys.argv[1], sys.argv[2], float(sys.argv[3])
    known = read_csv(out)
    names = sys.argv[4:] or sorted(d for d in os.listdir(segs) if d not in known and os.path.isdir(os.path.join(segs, d)))
    new_file = not os.path.exists(out)
    with open(out, "a", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=COLS)
        if new_file: w.writeheader()
        for name in names:
            if name in known:
                if known[name].get("smooth") == "1": print(name)
                continue
            try: q = measure(os.path.join(segs, name))
            except Exception as exc:
                print(f"{name}: could not measure ({exc})", file=sys.stderr); q = None
            if q is None:
                w.writerow({"patch": name, "median_angle": "", "p90_angle": "", "fold_fraction": "", "smooth": "0"}); continue
            smooth = q[1] <= max_angle
            w.writerow({"patch": name, "median_angle": f"{q[0]:.2f}", "p90_angle": f"{q[1]:.2f}", "fold_fraction": f"{q[2]:.4f}", "smooth": "1" if smooth else "0"})
            if smooth: print(name)
