#!/usr/bin/env bash
# Scout one eligible scroll: grow our own patches at random places on its predicted
# surface, render them, keep those that show papyrus fibre, then grow outward from the
# keepers once, and run the reader-v3 ink model (both depth directions) on everything kept.
# Usage: bash scout.sh <scroll> [random-patches] [expansion-patches] [workers]
#   e.g. bash scout.sh PHerc0125            defaults: 24 random, 24 expansion, 8 workers
# Load: [workers] CPU cores busy for growing and rendering, then the GPU for ink.
# Downloads: the scroll's "normal grids" (a helper file set the growing tool needs) the
#   first time, into ~/.VC3D/remote_cache; the script prints the size before fetching.
# Stop: Ctrl+C is safe; rerunning skips finished renders and ink.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
SCROLL="${1:?usage: scout.sh <scroll> [random] [expansion] [workers]}"; NR="${2:-24}"; NE="${3:-24}"; W="${4:-8}"
MIN_FIBRE="${MIN_FIBRE:-0.5}"
REPO="$HOME/Projects/vesuvius-mac"; LISTING="$(ls -t "$REPO"/notes/predictions-s3-*.txt | head -1)"
BLOCK="$(awk -v s="=================== $SCROLL" '$0==s{f=1;next} /^=====/{f=0} f' "$LISTING")"
PRED="$(echo "$BLOCK" | grep -o '[0-9]*-surface-[^ ]*-L0-th0.2\.zarr/' | head -1 | sed 's/\.zarr\/$//')"
VOL="$(echo "$BLOCK" | grep -o '[0-9]*-[0-9.]*um-[^ ]*-masked\.zarr/' | head -1 | sed 's/\/$//')"
VOX="$(echo "$VOL" | sed -E 's/^[0-9]+-([0-9.]+)um.*/\1/')"
[[ -n "$PRED" && -n "$VOL" && -n "$VOX" ]] || { echo "Could not find $SCROLL in $LISTING"; exit 1; }
B="s3://vesuvius-challenge-open-data/$SCROLL"; URL="https://vesuvius-challenge-open-data.s3.us-east-1.amazonaws.com/$SCROLL"
BIN="$HOME/Projects/villa/volume-cartographer/build-macos/bin"
ROOT="$HOME/Projects/vesuvius-data/scout/$SCROLL"; CTL="$REPO/search/scout/$SCROLL"
SEGS="$ROOT/segments"; VOLS="$ROOT/volumes"; INK="$ROOT/ink-reader3"; LOGS="$ROOT/logs"; REJ="$ROOT/rejected-segments"
CK="$HOME/Projects/vesuvius-data/checkpoints/reader-v3/reader-v3.pth"
NG="$HOME/.VC3D/remote_cache/s3/vesuvius-challenge-open-data/$SCROLL/representations/predictions/surfaces/$PRED.normal-grids"
mkdir -p "$SEGS" "$VOLS" "$INK" "$LOGS" "$REJ" "$CTL"
say() { echo "$(date '+%H:%M:%S') $*" | tee -a "$CTL/scout.log"; }
py() { ( cd "$HOME/Projects/villa/vesuvius" && uv run --extra models --with zarr python "$@" ); }
command -v caffeinate >/dev/null && caffeinate -i -w $$ &
say "scout $SCROLL: volume $VOL ($VOX um), prediction $PRED"
if [[ ! -d "$NG" || -z "$(ls "$NG" 2>/dev/null)" ]]; then
  say "normal grids not on this Mac yet; size on the server:"
  aws s3 ls --no-sign-request --recursive --summarize --human-readable "$B/representations/predictions/surfaces/$PRED.normal-grids/" | tail -2 | tee -a "$CTL/scout.log"
  say "downloading them now"
  mkdir -p "$NG"; aws s3 sync --no-sign-request --only-show-errors "$B/representations/predictions/surfaces/$PRED.normal-grids/" "$NG/" || { say "download failed"; exit 1; }
fi
params() { cat > "$ROOT/params-$1.json" <<JSON
{ "mode": "$1", "step_size": 20, "min_area_cm": 0.5, "generations": 50, "tgt_overlap_count": 3,
  "thread_limit": 1, "normal_grid_path": "$NG", "voxelsize": $VOX }
JSON
}
params seed; params expansion
grow_one() { nice -n 5 "$BIN/vc_grow_seg_from_seed" -v "$URL/representations/predictions/surfaces/$PRED.zarr" -t "$SEGS" -p "$ROOT/params-$1.json" --rng-seed "$2" > "$LOGS/grow-$1-$2.log" 2>&1; }
render_one() { [[ -d "$VOLS/$1.zarr" ]] && return 0
  nice -n 5 "$BIN/vc_render_tifxyz" --volume "$B/volumes/$VOL/" --segmentation "$SEGS/$1" --zarr-output "$VOLS/$1.zarr" \
    --scale 1 --group-idx 0 --num-slices 28 --cache-gb 4 --voxel-size "$VOX" --voxel-unit micrometer > "$LOGS/render-$1.log" 2>&1; }
export -f grow_one render_one; export BIN URL PRED SEGS ROOT LOGS VOLS B VOL VOX
round() {  # mode count
  local mode="$1" n="$2"; (( n > 0 )) || return 0
  ls "$SEGS" | sort > "$ROOT/.before"
  say "$mode round: growing $n patches with $W workers"
  local base=$(( $(date +%s) % 1000000 * 100 ))
  seq 1 "$n" | awk -v b="$base" '{print b+$1}' | xargs -P "$W" -I{} bash -c "grow_one $mode {}"
  ls "$SEGS" | sort > "$ROOT/.after"; local new; new="$(comm -13 "$ROOT/.before" "$ROOT/.after")"
  local count; count=$(echo "$new" | grep -c . || true)
  (( count > 0 )) || { say "$mode round grew nothing (see $LOGS/grow-$mode-*.log)"; return 0; }
  say "$mode round: $count patches grown; rendering"
  echo "$new" | xargs -P 4 -I{} bash -c 'render_one "{}"'
  local good; good="$(py "$REPO/scripts/texture_gate.py" --batch "$VOLS" "$CTL" "$MIN_FIBRE" $new 2>>"$CTL/scout.log")"
  for name in $new; do echo "$good" | grep -qx "$name" || { mv "$SEGS/$name" "$REJ/" 2>/dev/null; mv "$VOLS/$name.zarr" "$REJ/$name.zarr" 2>/dev/null; }; done
  say "$mode round: $(echo "$good" | grep -c . || true) of $count show papyrus fibre and are kept"
}
round seed "$NR"
[[ -n "$(ls "$SEGS")" ]] && round expansion "$NE" || say "no patch kept from the random round, so no expansion round"
kept=$(ls "$SEGS" | wc -l | tr -d ' ')
say "ink: reader-v3 on $kept kept patches, both directions"
for name in $(ls "$SEGS"); do
  o="$INK/${name}_reader3.tif"; [[ -f "$o" && -f "${o%.tif}_reverse.tif" ]] && continue
  ( cd "$HOME/Projects/villa/vesuvius" && nice -n 5 uv run --extra models python -m vesuvius.ink_detection.inference.infer \
      "$VOLS/$name.zarr" "$CK" "$o" --overlap 0.5 --blend-mode hann --batch-size 16 --device mps --direction both --no-compile ) > "${o%.tif}.log" 2>&1 \
    || say "ink FAILED for $name"
done
say "finished scout of $SCROLL: $kept patches kept, $(ls "$INK"/*_reverse.tif 2>/dev/null | wc -l | tr -d ' ') with ink pictures. Tell Claude: scout $SCROLL done."
