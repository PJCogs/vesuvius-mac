"""Which newly grown patches cover ground the confirmed patches have not covered?

Usage: python novelty.py <segments-dir> <min-new-share> <new-patch> [new-patch ...]

Every patch is a grid of 3D points. Space is cut into small cubes (40 voxels,
about 0.37 mm); a patch "covers" the cubes its points fall in. For each new
patch, in order, this measures the share of its cubes not already covered by
the confirmed patches (or by a new patch accepted just before it). Prints
"NOVELTY-OK" and then the names of the patches whose share is at least
<min-new-share>. The caller treats output without that first line as a failure
and keeps every patch, so a problem here can never throw good patches away.
"""
import os, sys
import numpy as np
from PIL import Image

CELL = 40.0

def cells(seg_dir):
    X, Y, Z = [np.asarray(Image.open(os.path.join(seg_dir, c + ".tif")), dtype=np.float32) for c in "xyz"]
    ok = X > 0
    q = np.floor(np.stack([X[ok], Y[ok], Z[ok]], -1) / CELL).astype(np.int64)
    return np.unique((q[:, 0] * 100003 + q[:, 1]) * 100003 + q[:, 2])

def main():
    segs, min_new, new = sys.argv[1], float(sys.argv[2]), sys.argv[3:]
    newset = set(new); covered = set()
    for name in sorted(os.listdir(segs)):
        if name in newset or not os.path.isdir(os.path.join(segs, name)): continue
        try: covered.update(cells(os.path.join(segs, name)).tolist())
        except Exception: continue
    keep = []
    for name in new:
        try: c = cells(os.path.join(segs, name))
        except Exception as exc:
            print(f"{name}: could not read ({exc})", file=sys.stderr); keep.append(name); continue   # unreadable: let the later gates decide
        if len(c) == 0: continue
        fresh = [v for v in c.tolist() if v not in covered]
        share = len(fresh) / len(c)
        print(f"{name} new-share {share:.2f}", file=sys.stderr)
        if share >= min_new:
            keep.append(name); covered.update(fresh)
    print("NOVELTY-OK")
    for name in keep: print(name)

if __name__ == "__main__":
    main()
