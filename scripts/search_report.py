"""Score and tabulate ink predictions from search-run.sh.

Usage: python search_report.py <search-root> <control-dir> [volumes-to-keep]

For every patch with at least two screening predictions, measures how well the
two checkpoints agree (Pearson correlation of the rescaled predictions, away
from the patch border), separately for the forward and reversed depth order.
Real ink should appear in the same place whichever checkpoint looks; noise
moves. Writes <control-dir>/report.csv (all patches, best first) and
<control-dir>/top-sheet.jpg (the 12 best-agreeing patches).

The score is a way to decide which patches a person should look at first. It
is not evidence of writing: papyrus texture that both checkpoints respond to
also scores high.
"""
import csv, glob, os, re, sys
import numpy as np
from PIL import Image, ImageDraw

Image.MAX_IMAGE_PIXELS = None
root, ctl = sys.argv[1], sys.argv[2]
ink = os.path.join(root, "ink")
pat = re.compile(r"^(?P<name>.+)_s(?P<seed>\d+)_(?P<step>\d+)(?P<rev>_reverse)?\.tif$")
runs = {}
for f in sorted(glob.glob(os.path.join(ink, "*.tif"))):
    m = pat.match(os.path.basename(f))
    if m:
        d = "reverse" if m["rev"] else "forward"
        runs.setdefault(m["name"], {}).setdefault(d, {})[f"s{m['seed']}_{m['step']}"] = f

def load(path):
    a = np.asarray(Image.open(path).convert("L"), dtype=np.float32)
    return np.clip((a - 64.0) * 2.0, 0, 255)   # display rescale (p - 0.25) / 0.5

def fibre_mask(name, shape):
    """Tile map from texture_gate.py, enlarged to the image: True where the scan shows papyrus fibre."""
    p = os.path.join(ctl, "maps", name + ".png")
    if not os.path.exists(p): return None
    return np.asarray(Image.open(p).convert("L").resize((shape[1], shape[0]), Image.NEAREST)) > 127

def agree(a, b, mask=None):
    h, w = a.shape; m = max(64, min(h, w) // 10)
    keep = (a > 0) | (b > 0)
    if mask is not None: keep &= mask          # score only where the patch lies on papyrus
    a, b, keep = a[m:h - m, m:w - m], b[m:h - m, m:w - m], keep[m:h - m, m:w - m]
    if keep.sum() < 10000 or keep.mean() < 0.2: return 0.0   # mostly-empty patches do not rank
    a, b = a[keep], b[keep]
    if a.std() < 1e-3 or b.std() < 1e-3: return 0.0
    return float(np.corrcoef(a, b)[0, 1])

# Surface quality (patch_quality.py): only patches that lie smoothly on a sheet
# are ranked. A crumpled patch cuts across many sheets, and that texture scores
# high for the wrong reason, so crumpled patches are listed last and never kept.
quality = {}
qpath = os.path.join(ctl, "quality.csv")
if os.path.exists(qpath):
    with open(qpath, newline="") as fh: quality = {r["patch"]: r for r in csv.DictReader(fh)}
epath = os.path.join(ctl, "empty.txt")
if os.path.exists(epath):
    for line in open(epath):
        if line.strip() in quality: quality[line.strip()]["smooth"] = "0"   # no scan data under the patch
rows = []
for name, dirs in runs.items():
    row = {"patch": name}
    if quality and quality.get(name, {}).get("smooth") != "1":
        rows.append(row); row["score"] = ""; continue      # crumpled or empty: not scored
    for d in ("forward", "reverse"):
        cks = sorted(dirs.get(d, {}).items())
        row[f"n_{d}"] = len(cks)
        if len(cks) >= 2:
            arrs = [load(p) for _, p in cks]
            if len({a.shape for a in arrs}) != 1: row[f"agree_{d}"] = ""; continue
            mask = fibre_mask(name, arrs[0].shape)
            pairs = [agree(arrs[i], arrs[j], mask) for i in range(len(arrs)) for j in range(i + 1, len(arrs))]
            mean = np.mean(arrs, axis=0)
            row[f"agree_{d}"] = round(float(np.mean(pairs)), 3)
            row[f"bright_{d}"] = round(float((mean > 128)[mask].mean() if mask is not None and mask.any() else (mean > 128).mean()), 4)
            row["size"] = f"{arrs[0].shape[1]}x{arrs[0].shape[0]}"
    vals = [row.get("agree_forward"), row.get("agree_reverse")]
    vals = [v for v in vals if isinstance(v, float)]
    # A page of writing is mostly blank papyrus. Where the model lights up a
    # large share of the patch it is responding to texture, so discount that.
    best = ""
    for d in ("forward", "reverse"):
        a, b = row.get(f"agree_{d}"), row.get(f"bright_{d}")
        if isinstance(a, float):
            s = a if b <= 0.20 else a * 0.20 / b
            best = s if best == "" else max(best, s)
    row["score"] = round(best, 3) if best != "" else ""
    rows.append(row)

for r in rows:
    q = quality.get(r["patch"], {})
    r["p90_angle"] = q.get("p90_angle", ""); r["smooth"] = q.get("smooth", "")
rows.sort(key=lambda r: (r["smooth"] == "1", r["score"] if isinstance(r["score"], float) else -1), reverse=True)
os.makedirs(ctl, exist_ok=True)
cols = ["patch", "smooth", "p90_angle", "size", "score", "agree_forward", "agree_reverse", "bright_forward", "bright_reverse", "n_forward", "n_reverse"]
with open(os.path.join(ctl, "report.csv"), "w", newline="") as fh:
    w = csv.DictWriter(fh, fieldnames=cols, extrasaction="ignore"); w.writeheader(); w.writerows(rows)

T, top = 360, [r for r in rows if isinstance(r["score"], float) and r["smooth"] == "1"][:12]
if top:
    sheet = Image.new("L", (6 * (T + 4), len(top) * (T + 22)), 0); draw = ImageDraw.Draw(sheet)
    for i, r in enumerate(top):
        x = 0; y = i * (T + 22)
        draw.text((4, y + 4), f"{r['patch']}  bend {r['p90_angle']}  score {r['score']}  fwd {r.get('agree_forward','')}  rev {r.get('agree_reverse','')}  {r.get('size','')}", fill=255)
        for d in ("forward", "reverse"):
            cks = sorted(runs[r["patch"]].get(d, {}).items())[:2]
            arrs = [load(p) for _, p in cks]
            tiles = arrs + ([np.mean(arrs, axis=0)] if len(arrs) == 2 and arrs[0].shape == arrs[1].shape else [])
            for a in tiles:
                im = Image.fromarray(a.astype(np.uint8)); im.thumbnail((T, T)); sheet.paste(im, (x, y + 20)); x += T + 4
            x = 3 * (T + 4)
    sheet.save(os.path.join(ctl, "top-sheet.jpg"), quality=85)
keep = int(sys.argv[3]) if len(sys.argv) > 3 else 400
with open(os.path.join(ctl, "keep-volumes.txt"), "w") as fh:
    fh.write("\n".join([r["patch"] for r in rows if r["smooth"] == "1"][:keep]) + "\n")
print(f"report: {len(rows)} patches, {sum(r['smooth'] == '1' for r in rows)} smooth, {len(top)} on the sheet")
for r in rows[:8]: print("  ", r["patch"], "smooth" if r["smooth"] == "1" else "crumpled", r["p90_angle"], r["score"], r.get("size", ""))
