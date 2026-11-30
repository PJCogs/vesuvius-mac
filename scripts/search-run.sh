#!/usr/bin/env bash
# Systematic ink search on one scroll: grow patches at random spots on the
# predicted sheet surfaces, render each, run the public ink_9um model, score
# and tabulate. Works in batches until a patch target or a time limit is hit.
#
# Usage: bash search-run.sh [max-patches] [hours] [grow-workers] [ink-workers]
#   defaults: 16 patches, 1 hour, 8 grow workers, 3 ink workers
#
# Suspend: create the file ~/Projects/vesuvius-mac/search/SUSPEND
#   (touch ~/Projects/vesuvius-mac/search/SUSPEND). The run stops before the
#   next batch; delete the file to allow runs again. Ctrl+C also stops it.
#   Everything finished so far is kept and never redone.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
MAXP="${1:-16}"; HOURS="${2:-1}"; GW="${3:-8}"; IW="${4:-3}"
SCROLL="PHerc0813"; VOL="20250821151723-9.362um-1.2m-113keV-masked.zarr"
PRED="20250821151723-surface-20260413222639-surface-m7-L0-th0.2"
URL="https://vesuvius-challenge-open-data.s3.us-east-1.amazonaws.com/$SCROLL"
GENERATIONS="${GENERATIONS:-50}"
INK_FLAGS="${INK_FLAGS:---no-compile}"   # compiling costs ~40 s per direction on small patches
KEEP_VOLUMES="${KEEP_VOLUMES:-40}"       # rendered volumes kept on disk (best-scoring); others can be re-rendered
BIN="$HOME/Projects/villa/volume-cartographer/build-macos/bin"
REPO="$HOME/Projects/vesuvius-mac"; CTL="$REPO/search"
ROOT="$HOME/Projects/vesuvius-data/search/$SCROLL"
SEGS="$ROOT/segments"; VOLS="$ROOT/volumes"; INK="$ROOT/ink"; LOGS="$ROOT/logs"
CK="$HOME/Projects/vesuvius-data/checkpoints/ink_9um"
NG="$HOME/.VC3D/remote_cache/s3/vesuvius-challenge-open-data/$SCROLL/representations/predictions/surfaces/$PRED.normal-grids"
mkdir -p "$SEGS" "$VOLS" "$INK" "$LOGS" "$CTL"
RUN="$(date +%Y%m%d-%H%M%S)"; STATUS="$CTL/status.txt"; RLOG="$CTL/run-$RUN.log"
say() { echo "$(date '+%H:%M:%S') $*" | tee -a "$RLOG"; echo "$(date '+%Y-%m-%d %H:%M:%S') [$RUN] $*" > "$STATUS"; }
stop_requested() { [[ -e "$CTL/SUSPEND" ]]; }

if stop_requested; then say "SUSPEND file present - not starting."; exit 0; fi
if [[ -e "$CTL/RUNNING.pid" ]] && kill -0 "$(cat "$CTL/RUNNING.pid")" 2>/dev/null; then
  echo "A search is already running (pid $(cat "$CTL/RUNNING.pid")). Not starting a second one."; exit 0; fi
echo $$ > "$CTL/RUNNING.pid"; trap 'rm -f "$CTL/RUNNING.pid"' EXIT
command -v caffeinate >/dev/null && caffeinate -i -w $$ &   # keep the Mac awake while this runs

PARAMS="$ROOT/growpatch-params.json"
cat > "$PARAMS" <<JSON
{ "mode": "seed", "step_size": 20, "min_area_cm": 0.5, "generations": $GENERATIONS,
  "thread_limit": 1, "normal_grid_path": "$NG", "voxelsize": 9.362 }
JSON
say "start: up to $MAXP patches, $HOURS h, $GW grow workers, $IW ink workers, $GENERATIONS generations"
DEADLINE=$(( SECONDS + $(printf '%.0f' "$(echo "$HOURS * 3600" | bc -l)") ))
done_patches=0; batch=0
SCREEN="42:075000 43:050000"      # two checkpoints for screening

grow_one() {  # $1 = rng seed
  nice -n 5 "$BIN/vc_grow_seg_from_seed" -v "$URL/representations/predictions/surfaces/$PRED.zarr" \
    -t "$SEGS" -p "$PARAMS" --rng-seed "$1" > "$LOGS/grow-$RUN-$1.log" 2>&1
}
render_one() {  # $1 = segment dir
  local name; name="$(basename "$1")"
  [[ -d "$VOLS/$name.zarr" ]] && return 0
  nice -n 5 "$BIN/vc_render_tifxyz" --volume "s3://vesuvius-challenge-open-data/$SCROLL/volumes/$VOL/" \
    --segmentation "$1" --zarr-output "$VOLS/$name.zarr" --scale 1 --group-idx 0 --num-slices 28 \
    --cache-gb 4 --voxel-size 9.362 --voxel-unit micrometer > "$LOGS/render-$name.log" 2>&1
}
ink_one() {  # $1 = name  $2 = seed:step
  local name="$1" seed="${2%%:*}" step="${2##*:}" o
  o="$INK/${name}_s${seed}_${step}.tif"
  [[ -f "$o" ]] && return 0
  [[ -d "$VOLS/$name.zarr" ]] || return 0
  ( cd "$HOME/Projects/villa/vesuvius" && nice -n 5 uv run --extra models python -m vesuvius.ink_detection.inference.infer \
      "$VOLS/$name.zarr" "$CK/hybrid_3d2d-seed$seed/step-$step.pth" "$o" \
      --overlap 0.5 --blend-mode hann --batch-size 32 --device mps --direction both $INK_FLAGS ) > "${o%.tif}.log" 2>&1
}
export -f grow_one render_one ink_one
export BIN URL PRED SEGS PARAMS LOGS RUN VOLS SCROLL VOL INK CK INK_FLAGS

while (( done_patches < MAXP )) && (( SECONDS < DEADLINE )); do
  if stop_requested; then say "SUSPEND file found - stopping after $done_patches patches."; break; fi
  batch=$((batch+1)); n=$GW; (( done_patches + n > MAXP )) && n=$(( MAXP - done_patches ))
  ls "$SEGS" 2>/dev/null | sort > "$ROOT/.before"
  say "batch $batch: growing $n patches"
  base=$(( $(date +%s) % 1000000 * 100 ))
  seq 1 "$n" | awk -v b="$base" '{print b+$1}' | xargs -P "$GW" -I{} bash -c 'grow_one {}'
  ls "$SEGS" 2>/dev/null | sort > "$ROOT/.after"
  new="$(comm -13 "$ROOT/.before" "$ROOT/.after")"
  count=$(echo "$new" | grep -c . || true)
  say "batch $batch: $count new patches; rendering"
  if (( count == 0 )); then say "batch $batch produced nothing (see $LOGS/grow-$RUN-*.log)"; done_patches=$((done_patches+n)); continue; fi
  echo "$new" | sed "s|^|$SEGS/|" | xargs -P 4 -I{} bash -c 'render_one "{}"'
  say "batch $batch: ink detection ($(echo $SCREEN | wc -w | tr -d ' ') checkpoints x 2 directions)"
  for name in $new; do for c in $SCREEN; do echo "$name $c"; done; done \
    | xargs -P "$IW" -L1 bash -c 'ink_one "$0" "$1"'
  done_patches=$((done_patches+n))
  ( cd "$HOME/Projects/villa/vesuvius" && uv run --extra models python "$REPO/scripts/search_report.py" "$ROOT" "$CTL" "$KEEP_VOLUMES" ) >> "$RLOG" 2>&1 \
    || say "report step failed (see $RLOG)"
  # Free disk: keep rendered volumes only for the best-scoring patches. A
  # volume is rebuilt from its segment in seconds if it is wanted again.
  if [[ -s "$CTL/keep-volumes.txt" ]]; then
    for z in "$VOLS"/*.zarr; do
      [[ -d "$z" ]] || continue
      grep -qx "$(basename "$z" .zarr)" "$CTL/keep-volumes.txt" || rm -rf "$z"
    done
  fi
  say "batch $batch done: $done_patches of $MAXP patches this run; $(ls "$SEGS" | wc -l | tr -d ' ') patches in total"
done
say "finished run: $done_patches patches attempted in $((SECONDS/60)) min. Report: $CTL/report.csv, sheet: $CTL/top-sheet.jpg"
