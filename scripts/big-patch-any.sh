#!/usr/bin/env bash
# Grow ONE large continuous patch around a chosen point on any scouted scroll (about 3 times wider than our
# usual patches), render it, check it shows papyrus fibre, and run two ink models (reader-v3 and
# dense_native) on it in both depth directions. A wide continuous surface shows whole lines of
# writing instead of a 19 mm window.
# Usage: bash big-patch-any.sh <scroll> <label> <x> <y> <z> [generations]     default 150 generations
# Load: one CPU core for growing (duration unknown for this size: 10-40 min is my guess), 4 cores for
#       rendering, then the GPU for about 15-20 minutes. Ctrl+C is safe.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
SCROLL="${1:?usage: big-patch-any.sh <scroll> <label> <x> <y> <z> [generations]}"; L="$2"; X="$3"; Y="$4"; Z="$5"; GEN="${6:-150}"
REPO="$HOME/Projects/vesuvius-mac"; LISTING="$(ls -t "$REPO"/notes/predictions-s3-*.txt | head -1)"
VOL="$(ls "$HOME/Projects/vesuvius-data/scout/$SCROLL/params-seed.json" >/dev/null 2>&1 && grep -o "[0-9]*-[0-9.]*um-[^ ]*-masked\.zarr" "$REPO/search/scout/$SCROLL/scout.log" | head -1)"
PRED="$(grep -o "[0-9]*-surface-[^ /]*-L0-th0\.2" "$REPO/search/scout/$SCROLL/scout.log" | head -1)"
VOX="$(echo "$VOL" | sed -E 's/^[0-9]+-([0-9.]+)um.*/\1/')"
[[ -n "$VOL" && -n "$PRED" && -n "$VOX" ]] || { echo "Could not read volume/prediction for $SCROLL from its scout.log. Scout it first."; exit 1; }
echo "   $SCROLL: volume $VOL ($VOX um), prediction $PRED"
B="s3://vesuvius-challenge-open-data/$SCROLL"; URL="https://vesuvius-challenge-open-data.s3.us-east-1.amazonaws.com/$SCROLL"
BIN="$HOME/Projects/villa/volume-cartographer/build-macos/bin"; D="$HOME/Projects/vesuvius-data"
ROOT="$D/scout/$SCROLL/big/$L"; SEGS="$ROOT/segments"; mkdir -p "$SEGS" "$ROOT/ink"
NG="$HOME/.VC3D/remote_cache/s3/vesuvius-challenge-open-data/$SCROLL/representations/predictions/surfaces/$PRED.normal-grids"
py() { ( cd "$HOME/Projects/villa/vesuvius" && uv run --extra models --with zarr python "$@" ); }
command -v caffeinate >/dev/null && caffeinate -i -w $$ &
if [[ -z "$(ls "$SEGS" 2>/dev/null)" ]]; then
  cat > "$ROOT/params.json" <<JSON
{ "mode": "seed", "step_size": 20, "min_area_cm": 0.5, "generations": $GEN, "thread_limit": 1, "normal_grid_path": "$NG", "voxelsize": $VOX }
JSON
  echo "== $(date +%H:%M) growing a $GEN-generation patch at ($X, $Y, $Z)"; s=$SECONDS
  "$BIN/vc_grow_seg_from_seed" -v "$URL/representations/predictions/surfaces/$PRED.zarr" -t "$SEGS" -p "$ROOT/params.json" --rng-seed 1 --seed "$X" "$Y" "$Z" > "$ROOT/grow.log" 2>&1
  echo "   growing took $(( (SECONDS-s)/60 )) min"
fi
NAME="$(ls "$SEGS" | head -1)"; [[ -n "$NAME" ]] || { echo "Nothing was grown. Last lines of the log:"; tail -5 "$ROOT/grow.log"; exit 1; }
echo "   patch: $NAME, area $(grep -o '"area_cm2": [0-9.]*' "$SEGS/$NAME/meta.json" | cut -d' ' -f2 | cut -c1-5) cm2"
if [[ ! -d "$ROOT/volume.zarr/0" ]]; then
  echo "== $(date +%H:%M) rendering 28 layers"; s=$SECONDS
  "$BIN/vc_render_tifxyz" --volume "$B/volumes/$VOL/" --segmentation "$SEGS/$NAME" --zarr-output "$ROOT/volume.zarr" --scale 1 --group-idx 0 --num-slices 28 \
    --cache-gb 8 --voxel-size $VOX --voxel-unit micrometer > "$ROOT/render.log" 2>&1 || { echo "render failed: see $ROOT/render.log"; exit 1; }
  echo "   rendering took $(( (SECONDS-s)/60 )) min, size $(du -sh "$ROOT/volume.zarr" | cut -f1)"
fi
py - "$ROOT/volume.zarr" "$VOX" <<'PY'
import sys, zarr, numpy as np
a = zarr.open(sys.argv[1], mode="r")["0"]; m = np.asarray(a[a.shape[0] // 2])
print(f"   picture is {a.shape[2]} x {a.shape[1]} pixels ({a.shape[2]*float(sys.argv[2])/1000:.0f} x {a.shape[1]*float(sys.argv[2])/1000:.0f} mm); {100*(m>0).mean():.0f}% of it holds scan data")
PY
ink() {  # tag checkpoint
  local o="$ROOT/ink/$1.tif"; [[ -f "$o" && -f "${o%.tif}_reverse.tif" ]] && { echo "   $1 already done"; return; }; local s=$SECONDS
  ( cd "$HOME/Projects/villa/vesuvius" && uv run --extra models python -m vesuvius.ink_detection.inference.infer "$ROOT/volume.zarr" "$2" "$o" \
      --overlap 0.5 --blend-mode hann --batch-size 16 --device mps --direction both --no-compile ) > "${o%.tif}.log" 2>&1 \
    && echo "   $1 done in $(( (SECONDS-s)/60 )) min" || echo "   FAILED $1 (see ${o%.tif}.log)"
}
echo "== $(date +%H:%M) ink models, both directions"
ink reader3 "$D/checkpoints/reader-v3/reader-v3.pth"
ink dense_native "$D/checkpoints/dense-native/dense_native_016000.pth"
echo "== $(date +%H:%M) finished big patch '$L'. Tell Claude: big patch $L done."
