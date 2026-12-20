"""Add scout patches of one scroll to the patch viewer (vesuvius-data/viewer).

Usage: python build_viewer_scout.py <scout-root> <viewer-dir> [max-new]
  e.g. python build_viewer_scout.py ~/Projects/vesuvius-data/scout/PHerc0257 ~/Projects/vesuvius-data/viewer
Patches come from two lists in <scout-root>:
  tested.csv       patches that went through the four-model and depth tests (written by Claude's check)
  viewer-list.csv  extra first-look patches: name,dir,strong_pct
For each patch it writes one JPEG per depth layer, a thumbnail of the ink picture, and one
overlay per ink picture that exists (reader-v3 both directions; ink_9um s42 and s43,
dense_native and Hecate in the tested direction). Patches already built are skipped unless
their status changed. Then it rewrites <viewer-dir>/patches.js, keeping every other entry.
Needs the zarr module, so it runs from Claude's side, not in the Mac environment.
"""
import csv, json, os, sys, time
import numpy as np, zarr
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
root, out = [os.path.expanduser(a) for a in sys.argv[1:3]]
max_new = int(sys.argv[3]) if len(sys.argv) > 3 else 10 ** 6
scroll = os.path.basename(root.rstrip("/")); t0 = time.time()
AREAS = {"PHerc0257": [("rows area", (4033, 3482, 13136)), ("second area", (4660, 3939, 4783)), ("third area", (4292, 2585, 9860))]}
want = {}
p = os.path.join(root, "viewer-list.csv")
if os.path.exists(p):
    for r in csv.reader(open(p)):
        if r and r[0].startswith("auto_grown_"): want[r[0]] = {"dir": r[1], "strong": float(r[2]), "status": "first look"}
p = os.path.join(root, "tested.csv")
if os.path.exists(p):
    for r in csv.DictReader(open(p)):
        if r["verdict"] == "error": continue
        want[r["patch"]] = {"dir": r["dir"], "strong": float(r["strong_pct"]), "tested": True,
                            "status": "confirmed" if r["verdict"] == "confirmed" else "tested, not confirmed"}
def ink8(a): return np.clip((a.astype(np.float32) - 64) * 2, 0, 255).astype(np.uint8)
built = 0
for name, w in sorted(want.items(), key=lambda kv: (kv[1]["status"] != "confirmed", -kv[1]["strong"])):
    vol = os.path.join(root, "volumes", name + ".zarr"); d = os.path.join(out, "data", name); mp = os.path.join(d, "meta.json")
    if not os.path.isdir(os.path.join(vol, "0")): continue
    old = json.load(open(mp)) if os.path.exists(mp) else None
    if old and old.get("status") == w["status"] and old.get("dir") == w["dir"]: continue
    if built >= max_new or time.time() - t0 > 140: break
    os.makedirs(d, exist_ok=True)
    V = np.asarray(zarr.open(vol, "r")["0"][:])
    mid = V[V.shape[0] // 2]; px = mid[mid > 0]
    lo, hi = (np.percentile(px, [1, 99]) if px.size else (0, 255))
    lut = (np.clip((np.arange(256) - lo) / max(hi - lo, 1), 0, 1) * 255).astype(np.uint8)
    if not old:
        for k in range(V.shape[0]):
            Image.fromarray(lut[V[k]]).save(os.path.join(d, f"L{k:02d}.jpg"), quality=80)
    sfx = lambda dr: "_reverse" if dr == "rev" else ""
    dr = w["dir"]; ov = {}
    def add(key, label, path, png=False):
        if not os.path.exists(path): return
        a = np.asarray(Image.open(path).convert("L"))
        if png:
            if a.shape != mid.shape: a = np.asarray(Image.fromarray(a).resize(mid.shape[::-1], Image.BILINEAR))
            a = np.clip(a.astype(np.float32) * 1.5, 0, 255).astype(np.uint8)
        else: a = ink8(a)
        Image.fromarray(a).save(os.path.join(d, key + ".jpg"), quality=80); ov[key] = label
    word = {"fwd": "forward", "rev": "reversed"}; od = "rev" if dr == "fwd" else "fwd"
    add("r3_" + dr, "reader-v3, " + word[dr] + " (the direction with ink)", os.path.join(root, "ink-reader3", name + "_reader3" + sfx(dr) + ".tif"))
    add("r3_" + od, "reader-v3, " + word[od] + " (other direction)", os.path.join(root, "ink-reader3", name + "_reader3" + sfx(od) + ".tif"))
    for k, lab in (("s42", "ink_9um seed 42"), ("s43", "ink_9um seed 43"), ("dn", "dense_native")):
        add(k + "_" + dr, lab + ", " + word[dr], os.path.join(root, "crosscheck", name + "_" + k + sfx(dr) + ".tif"))
    add("hecate_" + dr, "Hecate, " + word[dr], os.path.join(root, "crosscheck", name + "_hecate_" + dr + ".png"), png=True)
    tp = os.path.join(d, "r3_" + dr + ".jpg")
    th = Image.open(tp) if os.path.exists(tp) else Image.fromarray(lut[mid])
    if dr == "fwd": th = th.transpose(Image.FLIP_LEFT_RIGHT)
    th.resize((160, 160)).save(os.path.join(d, "thumb.jpg"), quality=75)
    area = ""
    try:
        X, Y, Z = [np.asarray(Image.open(os.path.join(root, "segments", name, c + ".tif"))) for c in "xyz"]; g = X > 0
        c = np.array([X[g].mean(), Y[g].mean(), Z[g].mean()]); vox = float(json.load(open(os.path.join(root, "params-seed.json"))).get("voxelsize", 9.362))
        best = min(((np.linalg.norm(c - np.array(a)) * vox / 1000, n) for n, a in AREAS.get(scroll, [])), default=None)
        if best: area = best[1] if best[0] <= 25 else "outside the known areas"
    except Exception: pass
    papyrus = float((mid > (lo + 0.35 * (hi - lo))).mean())
    json.dump({"name": name, "scroll": scroll, "layers": int(V.shape[0]), "width": int(V.shape[2]), "height": int(V.shape[1]),
               "bend": 0.0, "papyrus": round(papyrus, 3), "inks": list(ov), "ov": ov, "status": w["status"], "dir": dr,
               "mirror": dr == "fwd", "strong": w["strong"], "area": area, "score": None}, open(mp, "w"))
    built += 1
# rewrite patches.js: keep every entry of other scrolls and training pages, refresh this scroll's
pj = os.path.join(out, "patches.js"); keep = []
if os.path.exists(pj):
    s = open(pj).read(); keep = [e for e in json.loads(s[s.index("["):s.rindex("]") + 1]) if e.get("scroll") != scroll]
mine = []
for name in sorted(want):
    mp = os.path.join(out, "data", name, "meta.json")
    if os.path.exists(mp): mine.append(json.load(open(mp)))
open(pj, "w").write("window.PATCHES = " + json.dumps(keep + mine) + ";\n")
todo = sum(1 for n in want if not os.path.exists(os.path.join(out, "data", n, "meta.json")) and os.path.isdir(os.path.join(root, "volumes", n + ".zarr", "0")))
print(f"built {built} this call in {time.time() - t0:.0f} s; {len(mine)} {scroll} patches and {len(keep)} others in the viewer; {todo} still to build")
