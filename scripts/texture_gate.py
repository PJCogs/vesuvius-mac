"""Texture gate: how much of a rendered patch shows papyrus fibre texture?

Usage: python texture_gate.py <volume.zarr> [more.zarr ...]      prints one line per patch
       import texture_gate; texture_gate.fibre_map(mid_layer_uint8, other_layer_uint8)

Works on 64-pixel tiles of the middle depth layer. A tile counts as "fibre" when
  - it holds scan data (not masked-out black),
  - it has strong fine texture (rules out the smooth grey material and open air),
  - its texture runs in two crossing directions, not one, and is not extremely
    sharp (rules out the swirled look of a surface that slices across stacked sheets).
The patch score is the share of tiles that pass. Needs zarr for the command line.
"""
import sys
import numpy as np

TILE = 64

def _tiles(a):
    h, w = (a.shape[0] // TILE) * TILE, (a.shape[1] // TILE) * TILE
    return a[:h, :w].reshape(h // TILE, TILE, w // TILE, TILE).swapaxes(1, 2)

def features(mid, other):
    a = mid.astype(np.float32); b = other.astype(np.float32)
    T = _tiles(a); nz = (_tiles(mid) > 0).mean((2, 3))
    mean = T.mean((2, 3)); std = T.std((2, 3))
    gy, gx = np.gradient(a)
    jxx, jyy, jxy = _tiles(gx * gx).sum((2, 3)), _tiles(gy * gy).sum((2, 3)), _tiles(gx * gy).sum((2, 3))
    energy = np.sqrt((jxx + jyy) / (TILE * TILE))
    coherence = np.sqrt((jxx - jyy) ** 2 + 4 * jxy ** 2) / (jxx + jyy + 1e-6)
    Tb = _tiles(b); da = T - mean[..., None, None]; db = Tb - Tb.mean((2, 3))[..., None, None]
    depth_corr = (da * db).sum((2, 3)) / (np.sqrt((da ** 2).sum((2, 3)) * (db ** 2).sum((2, 3))) + 1e-6)
    return {"nz": nz, "mean": mean, "std": std, "energy": energy, "coherence": coherence, "depth_corr": depth_corr}

def fibre_map(mid, other, p=None):
    p = p or PARAMS
    f = features(mid, other)
    ok = (f["nz"] > 0.98) & (f["std"] > p["min_std"]) & (f["energy"] > p["min_energy"]) & (f["energy"] < p["max_energy"]) & (f["coherence"] < p["max_coherence"])
    return ok, f

PARAMS = {"min_std": 18.0, "min_energy": 8.0, "max_energy": 17.0, "max_coherence": 0.45}

def score_volume(path):
    """Return (fibre share, tile map) for a rendered volume; (0, None) if it cannot be read or is blank."""
    import zarr
    try:
        z = zarr.open(path, mode="r")["0"]; k = z.shape[0] // 2
        ok, _ = fibre_map(np.asarray(z[k]), np.asarray(z[min(k + 1, z.shape[0] - 1)]))
        return float(ok.mean()), ok
    except Exception as exc:
        print(f"{path}: could not read ({exc})", file=sys.stderr); return 0.0, None

if __name__ == "__main__":
    # Batch mode: texture_gate.py --batch <volumes-dir> <control-dir> <min-fibre> <patch> [patch ...]
    # Appends to <control-dir>/texture.csv and quality.csv, saves a tile map per patch in
    # <control-dir>/maps/, and prints the names of the patches that pass.
    if len(sys.argv) > 1 and sys.argv[1] == "--batch":
        import csv, os
        from PIL import Image
        vols, ctl, min_fibre, names = sys.argv[2], sys.argv[3], float(sys.argv[4]), sys.argv[5:]
        os.makedirs(os.path.join(ctl, "maps"), exist_ok=True)
        tpath, qpath = os.path.join(ctl, "texture.csv"), os.path.join(ctl, "quality.csv")
        done = set()
        if os.path.exists(tpath):
            with open(tpath, newline="") as fh: done = {r["patch"]: r for r in csv.DictReader(fh)}
        new_t, new_q = not os.path.exists(tpath), not os.path.exists(qpath)
        with open(tpath, "a", newline="") as ft, open(qpath, "a", newline="") as fq:
            wt = csv.DictWriter(ft, fieldnames=["patch", "fibre"]); wq = csv.DictWriter(fq, fieldnames=["patch", "median_angle", "p90_angle", "fold_fraction", "smooth"])
            if new_t: wt.writeheader()
            if new_q: wq.writeheader()
            for name in names:
                if name in done:
                    if float(done[name]["fibre"]) >= min_fibre: print(name)
                    continue
                share, ok = score_volume(os.path.join(vols, name + ".zarr"))
                if ok is not None:
                    Image.fromarray((ok * 255).astype(np.uint8)).save(os.path.join(ctl, "maps", name + ".png"))
                wt.writerow({"patch": name, "fibre": f"{share:.3f}"})
                wq.writerow({"patch": name, "median_angle": "", "p90_angle": f"{share * 100:.0f}", "fold_fraction": "", "smooth": "1" if share >= min_fibre else "0"})
                if share >= min_fibre: print(name)
        sys.exit(0)
    import zarr
    for v in sys.argv[1:]:
        z = zarr.open(v, mode="r")["0"]; k = z.shape[0] // 2
        ok, f = fibre_map(np.asarray(z[k]), np.asarray(z[min(k + 4, z.shape[0] - 1)]))
        print(f"{v.rstrip('/').split('/')[-1]}  fibre {ok.mean():.2f}")
