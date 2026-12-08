#!/usr/bin/env bash
# Small test of the growing tool's own "expansion" mode: it picks a starting
# point ON an existing patch, where the predicted sheet is confirmed, and grows
# a new patch from there. Only the patches already known to be usable are
# offered as parents. Grows a handful, measures them, renders them, and prints
# a table. Nothing here touches the main search folders except to read them.
# Usage: bash expansion-test.sh [count]      default 6
# Load: moderate, up to 6 CPU cores for roughly 5-10 minutes. No GPU.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
N="${1:-6}"
SCROLL="PHerc0813"; VOL="20250821151723-9.362um-1.2m-113keV-masked.zarr"
PRED="20250821151723-surface-20260413222639-surface-m7-L0-th0.2"
URL="https://vesuvius-challenge-open-data.s3.us-east-1.amazonaws.com/$SCROLL"
BIN="$HOME/Projects/villa/volume-cartographer/build-macos/bin"
REPO="$HOME/Projects/vesuvius-mac"; CTL="$REPO/search"
ROOT="$HOME/Projects/vesuvius-data/search/$SCROLL"; SEGS="$ROOT/segments"
T="$ROOT/expansion-test"; GOOD="$T/segments"; TV="$T/volumes"; TL="$T/logs"
NG="$HOME/.VC3D/remote_cache/s3/vesuvius-challenge-open-data/$SCROLL/representations/predictions/surfaces/$PRED.normal-grids"
mkdir -p "$GOOD" "$TV" "$TL"
py() { ( cd "$HOME/Projects/villa/vesuvius" && uv run --extra models python "$@" ); }

echo "== $(date +%H:%M) copying usable patches to serve as parents"
for name in $(py "$REPO/scripts/patch_quality.py" --list-smooth "$CTL/quality.csv"); do
  [[ -d "$GOOD/$name" ]] || cp -R "$SEGS/$name" "$GOOD/"
done
echo "   parents available: $(ls "$GOOD" | wc -l | tr -d ' ')"
cat > "$T/params.json" <<JSON
{ "mode": "expansion", "step_size": 20, "min_area_cm": 0.5, "generations": 50,
  "thread_limit": 1, "normal_grid_path": "$NG", "voxelsize": 9.362 }
JSON
ls "$GOOD" | sort > "$T/.before"
echo "== $(date +%H:%M) growing $N patches in expansion mode"
base=$(( $(date +%s) % 1000000 * 100 ))
seq 1 "$N" | awk -v b="$base" '{print b+$1}' | xargs -P 6 -I{} bash -c \
  'nice -n 5 "$0/vc_grow_seg_from_seed" -v "$1" -t "$2" -p "$3" --rng-seed {} > "$4/grow-{}.log" 2>&1' \
  "$BIN" "$URL/representations/predictions/surfaces/$PRED.zarr" "$GOOD" "$T/params.json" "$TL"
ls "$GOOD" | sort > "$T/.after"
new="$(comm -13 "$T/.before" "$T/.after")"
echo "   new patches: $(echo "$new" | grep -c . || true)"
if [[ -z "$new" ]]; then
  echo "Nothing was grown. Last lines of one log:"; tail -5 "$(ls -t "$TL"/grow-*.log | head -1)"; echo "Tell Claude: expansion test grew nothing."; exit 0
fi
echo "== $(date +%H:%M) measuring bend"
py "$REPO/scripts/patch_quality.py" "$GOOD" "$T/quality.csv" 15 $new > /dev/null
echo "== $(date +%H:%M) rendering"
for name in $new; do
  nice -n 5 "$BIN/vc_render_tifxyz" --volume "s3://vesuvius-challenge-open-data/$SCROLL/volumes/$VOL/" \
    --segmentation "$GOOD/$name" --zarr-output "$TV/$name.zarr" --scale 1 --group-idx 0 --num-slices 28 \
    --cache-gb 4 --voxel-size 9.362 --voxel-unit micrometer > "$TL/render-$name.log" 2>&1
done
echo "== results (a real patch renders to more than 30 MB)"
for name in $new; do
  bend="$(grep "^$name," "$T/quality.csv" | cut -d, -f3)"
  mb=$(( $(du -sk "$TV/$name.zarr" 2>/dev/null | cut -f1) / 1024 ))
  seedline="$(grep -h -m1 "starting seed" "$TL"/grow-*.log 2>/dev/null | head -1)"
  echo "   $name  bend ${bend:-?} degrees  rendered ${mb} MB"
done
grep -h "found potential overlapping starting seed" "$TL"/grow-*.log 2>/dev/null | tail -n "$N" | sed 's/^/   /'
echo "== $(date +%H:%M) done. Tell Claude: expansion test done."
