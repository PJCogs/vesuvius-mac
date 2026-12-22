#!/usr/bin/env bash
# Aimed scout: grow ordinary patches right next to patches we name, instead of wherever the
# growing tool chooses. The tool's "expansion" mode starts from the edge of a patch it finds in
# its target folder, so this script gives it a small folder (the pool) holding only the named
# patches. Whatever it grows is rendered, kept only if it shows papyrus fibre, and read by
# reader-v3 in both depth directions. Kept patches join the pool, so the covered area grows
# outward round by round. Kept patches also go into the usual scout folders, so the viewer and
# every check work unchanged.
# (First version, 2026-12-20, used explicit starting points on the rim of the named patches. All
#  8 test patches cut across layers, as the wide patches did. Explicit points are withdrawn.)
# Usage: bash scout-near.sh <scroll> <label> <patches-per-round> <rounds> <workers> <patch-number> [more...]
#   e.g. bash scout-near.sh PHerc0257 second 8 1 6 216071514868 216221005325     (day test)
#        bash scout-near.sh PHerc0257 second 24 12 12 216071514868 216221005325  (a night)
#   <patch-number> is the end of a patch name, as used with crosscheck.sh.
# Load: [workers] CPU cores for growing, 4 for rendering, then the GPU for ink. A round of 8
#   takes roughly 15 to 30 minutes; of 24 with 12 workers, roughly 30 to 45.
# Stop: Ctrl+C is safe, or touch ~/Projects/vesuvius-mac/search/SUSPEND (stops before the next round).
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
U="usage: scout-near.sh <scroll> <label> <points-per-round> <rounds> <workers> <patch-number> [more...]"
SCROLL="${1:?$U}"; LABEL="${2:?$U}"; N="${3:?$U}"; ROUNDS="${4:?$U}"; W="${5:?$U}"; shift 5; [[ $# -ge 1 ]] || { echo "$U"; exit 1; }
for v in "$N" "$ROUNDS" "$W"; do [[ "$v" =~ ^[0-9]+$ ]] || { echo "points, rounds and workers must be whole numbers; got '$v'"; exit 1; }; done
MIN_FIBRE="${MIN_FIBRE:-0.5}"
REPO="$HOME/Projects/vesuvius-mac"; C="$REPO/search"; CTL="$C/scout/$SCROLL"
VOL="$(grep -o "[0-9]*-[0-9.]*um-[^ ]*-masked\.zarr" "$CTL/scout.log" 2>/dev/null | head -1)"
PRED="$(grep -o "[0-9]*-surface-[^ /]*-L0-th0\.2" "$CTL/scout.log" 2>/dev/null | head -1)"
VOX="$(echo "$VOL" | sed -E 's/^[0-9]+-([0-9.]+)um.*/\1/')"
[[ -n "$VOL" && -n "$PRED" && -n "$VOX" ]] || { echo "Could not read volume/prediction for $SCROLL from its scout.log. Scout it first."; exit 1; }
B="s3://vesuvius-challenge-open-data/$SCROLL"; URL="https://vesuvius-challenge-open-data.s3.us-east-1.amazonaws.com/$SCROLL"
BIN="$HOME/Projects/villa/volume-cartographer/build-macos/bin"
ROOT="$HOME/Projects/vesuvius-data/scout/$SCROLL"
SEGS="$ROOT/segments"; VOLS="$ROOT/volumes"; INK="$ROOT/ink-reader3"; LOGS="$ROOT/logs"; REJ="$ROOT/rejected-segments"
CK="$HOME/Projects/vesuvius-data/checkpoints/reader-v3/reader-v3.pth"
[[ -f "$ROOT/params-expansion.json" ]] || { echo "No params-expansion.json in $ROOT. Scout $SCROLL first."; exit 1; }
POOL="$ROOT/near-$LABEL/pool"; KEPT="$CTL/near-$LABEL-kept.txt"; mkdir -p "$POOL"; touch "$KEPT"
say() { echo "$(date '+%H:%M:%S') $*" | tee -a "$CTL/scout.log"; }
py() { ( cd "$HOME/Projects/villa/vesuvius" && uv run --extra models --with zarr python "$@" ); }
command -v caffeinate >/dev/null && caffeinate -i -w $$ &
PARENTS=()
for suf in "$@"; do
  p="$(ls "$SEGS" | grep -- "${suf}\$" | head -1)"
  [[ -n "$p" ]] && PARENTS+=("$p") || echo "   no kept patch ends in $suf; skipped"
done
[[ ${#PARENTS[@]} -ge 1 ]] || { echo "None of the named patches was found in $SEGS."; exit 1; }
grow_pool() { nice -n 5 "$BIN/vc_grow_seg_from_seed" -v "$URL/representations/predictions/surfaces/$PRED.zarr" -t "$POOL" -p "$ROOT/params-expansion.json" \
    --rng-seed "$1" > "$LOGS/grow-near-$1.log" 2>&1; }
render_one() { [[ -d "$VOLS/$1.zarr" ]] && return 0
  nice -n 5 "$BIN/vc_render_tifxyz" --volume "$B/volumes/$VOL/" --segmentation "$SEGS/$1" --zarr-output "$VOLS/$1.zarr" \
    --scale 1 --group-idx 0 --num-slices 28 --cache-gb 4 --voxel-size "$VOX" --voxel-unit micrometer > "$LOGS/render-$1.log" 2>&1; }
export -f grow_pool render_one; export BIN URL PRED SEGS ROOT LOGS VOLS B VOL VOX POOL
for p in "${PARENTS[@]}"; do [[ -d "$POOL/$p" ]] || cp -R "$SEGS/$p" "$POOL/$p"; done
while read -r k; do [[ -n "$k" && -d "$SEGS/$k" && ! -d "$POOL/$k" ]] && cp -R "$SEGS/$k" "$POOL/$k"; done < "$KEPT"
say "aimed scout '$LABEL' on $SCROLL: $N patches per round, up to $ROUNDS rounds, $W workers, around ${PARENTS[*]}"
r=0
while (( r < ROUNDS )); do
  [[ -e "$C/SUSPEND" ]] && { say "SUSPEND file found - stopping."; break; }
  r=$((r+1))
  ls "$POOL" | sort > "$ROOT/.before"
  say "round $r: growing $N patches with $W workers from a pool of $(ls "$POOL" | wc -l | tr -d ' ')"
  base=$(( $(date +%s) % 1000000 * 100 ))
  seq 1 "$N" | awk -v b="$base" '{print b+$1}' | xargs -P "$W" -I{} bash -c "grow_pool {}"
  ls "$POOL" | sort > "$ROOT/.after"; new="$(comm -13 "$ROOT/.before" "$ROOT/.after")"
  count=$(echo "$new" | grep -c . || true)
  (( count > 0 )) || { say "round $r grew nothing (see $LOGS/grow-near-*.log)"; continue; }
  for name in $new; do cp -R "$POOL/$name" "$SEGS/$name"; done
  say "round $r: $count patches grown; rendering"
  echo "$new" | xargs -P 4 -I{} bash -c 'render_one "{}"'
  good="$(py "$REPO/scripts/texture_gate.py" --batch "$VOLS" "$CTL" "$MIN_FIBRE" $new 2>>"$CTL/scout.log")"
  for name in $new; do
    if echo "$good" | grep -qx "$name"; then echo "$name" >> "$KEPT"
    else mv "$SEGS/$name" "$REJ/" 2>/dev/null; mv "$VOLS/$name.zarr" "$REJ/$name.zarr" 2>/dev/null; rm -rf "$POOL/$name"; fi
  done
  say "round $r: $(echo "$good" | grep -c . || true) of $count show papyrus fibre and are kept"
  for name in $good; do
    o="$INK/${name}_reader3.tif"; [[ -f "$o" && -f "${o%.tif}_reverse.tif" ]] && continue
    ( cd "$HOME/Projects/villa/vesuvius" && nice -n 5 uv run --extra models python -m vesuvius.ink_detection.inference.infer \
        "$VOLS/$name.zarr" "$CK" "$o" --overlap 0.5 --blend-mode hann --batch-size 16 --device mps --direction both --no-compile ) > "${o%.tif}.log" 2>&1 \
      || say "ink FAILED for $name"
  done
  say "round $r done: $(grep -c . "$KEPT") patches kept so far in '$LABEL'"
done
say "aimed scout '$LABEL' finished after $r rounds: $(grep -c . "$KEPT") patches kept (list: $KEPT). Tell Claude: aimed scout $LABEL done."
