"""Build image tiles for the patch viewer (viewer/index.html).

Usage: python build_viewer.py <search-root> <control-dir> <viewer-dir> [max-new]
For every smooth patch with a rendered volume, writes one JPEG per depth layer,
the ink model's output (forward and reversed), and a thumbnail, then rewrites
<viewer-dir>/patches.js. Patches already built are skipped. Needs the zarr
module, so it runs from Claude's side, not in the Mac environment.
"""
import csv, json, os, sys, time
import numpy as np, zarr
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
root, ctl, out = sys.argv[1:4]
max_new = int(sys.argv[4]) if len(sys.argv) > 4 else 10 ** 6
t0 = time.time()
quality = {r["patch"]: r for r in csv.DictReader(open(os.path.join(ctl, "quality.csv")))}
scores = {}
if os.path.exists(os.path.join(ctl, "report.csv")):
    scores = {r["patch"]: r.get("score", "") for r in csv.DictReader(open(os.path.join(ctl, "report.csv")))}
built = 0
def _score(n):
    try: return float(scores.get(n, "") or -1)
    except ValueError: return -1.0
# best-scoring patches first, so a capped build holds the ones most worth a look
for name, q in sorted(quality.items(), key=lambda kv: -_score(kv[0])):
    if q.get("smooth") != "1": continue
    vol = os.path.join(root, "volumes", name + ".zarr"); d = os.path.join(out, "data", name)
    if os.path.exists(os.path.join(d, "meta.json")) or not os.path.isdir(os.path.join(vol, "0")): continue
    if built >= max_new or time.time() - t0 > 140: break
    os.makedirs(d, exist_ok=True)
    V = np.asarray(zarr.open(vol, "r")["0"][:])
    mid = V[V.shape[0] // 2]; p = mid[mid > 0]
    lo, hi = (np.percentile(p, [1, 99]) if p.size else (0, 255))
    lut = (np.clip((np.arange(256) - lo) / max(hi - lo, 1), 0, 1) * 255).astype(np.uint8)
    for k in range(V.shape[0]):
        Image.fromarray(lut[V[k]]).save(os.path.join(d, f"L{k:02d}.jpg"), quality=80)
    Image.fromarray(lut[mid]).resize((160, 160)).save(os.path.join(d, "thumb.jpg"), quality=75)
    inks = {}
    for key, suf in (("ink_fwd", "_s42_075000"), ("ink_rev", "_s42_075000_reverse"), ("ink2_fwd", "_s43_050000"), ("ink2_rev", "_s43_050000_reverse")):
        f = os.path.join(root, "ink", name + suf + ".tif")
        if os.path.exists(f):
            a = np.clip((np.asarray(Image.open(f).convert("L"), dtype=np.float32) - 64) * 2, 0, 255).astype(np.uint8)
            Image.fromarray(a).save(os.path.join(d, key + ".jpg"), quality=80); inks[key] = True
    # share of the middle layer that is papyrus rather than empty space
    papyrus = float((mid > (lo + 0.35 * (hi - lo))).mean())
    json.dump({"name": name, "layers": int(V.shape[0]), "width": int(V.shape[2]), "height": int(V.shape[1]),
               "bend": float(q["p90_angle"]), "papyrus": round(papyrus, 3), "inks": sorted(inks)}, open(os.path.join(d, "meta.json"), "w"))
    built += 1
metas = []
for name in sorted(os.listdir(os.path.join(out, "data"))):
    m = os.path.join(out, "data", name, "meta.json")
    if os.path.exists(m) and (name.startswith("train_") or quality.get(name, {}).get("smooth") == "1" or '"scroll"' in open(m).read()):
        j = json.load(open(m)); s = scores.get(name, "")
        if j["width"] * j["height"] > 9e6: continue      # too large for the browser to hold 28 layers of
        j["score"] = float(s) if s not in ("", None) else None; metas.append(j)
open(os.path.join(out, "patches.js"), "w").write("window.PATCHES = " + json.dumps(metas) + ";\n")
todo = sum(1 for n, q in quality.items() if q.get("smooth") == "1" and os.path.isdir(os.path.join(root, "volumes", n + ".zarr", "0")) and not os.path.exists(os.path.join(out, "data", n, "meta.json")))
print(f"built {built} this call in {time.time() - t0:.0f} s; {len(metas)} patches in the viewer; {todo} still to build")
