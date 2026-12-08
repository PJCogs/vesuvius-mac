#!/usr/bin/env bash
# Search, version 2. Grows new patches outward from patches already confirmed to
# lie on papyrus (the growing tool's "expansion" mode), renders each, keeps only
# those whose scan shows fibre texture (texture_gate.py), runs the ink model on
# the keepers and ranks them. Rejected patches are moved aside so they are never
# used as a starting point. New patches that mostly re-cover old ground are set
# aside before rendering (novelty.py).
#
# Usage: bash search-expand.sh [max-patches] [hours] [grow-workers] [ink-workers]
#   defaults: 12 patches, 1 hour, 6 grow workers, 2 ink workers
# Suspend: touch ~/Projects/vesuvius-mac/search/SUSPEND   (stops before the next batch)
# Pause:   bash ~/Projects/vesuvius-mac/scripts/pause.sh     Stop: Ctrl+C
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"
MAXP="${1:-12}"; HOURS="${2:-1}"; GW="${3:-6}"; IW="${4:-2}"
MIN_FIBRE="${MIN_FIBRE:-0.5}"            # share of a patch that must show fibre texture
MIN_NEW="${MIN_NEW:-0.3}"                # share of a new patch that must be ground not covered before
OVERLAP="${OVERLAP:-3}"                  # tgt_overlap_count: start where fewer than this-1 patches already overlap
SCROLL="PHerc0813"; VOL="20250821151723-9.362um-1.2m-113keV-masked.zarr"
PRED="20250821151723-surface-20260413222639-surface-m7-L0-th0.2"
URL="https://vesuvius-challenge-open-data.s3.us-east-1.amazonaws.com/$SCROLL"
BIN="$HOME/Projects/villa/volume-cartographer/build-macos/bin"
REPO="$HOME/Projects/vesuvius-mac"; CTL0="$REPO/search"; CTL="$CTL0/v2"
OLD="$HOME/Projects/vesuvius-data/search/$SCROLL"; ROOT="$OLD/v2"
SEGS="$ROOT/segments"; VOLS="$ROOT/volumes"; INK="$ROOT/ink"; LOGS="$ROOT/logs"; REJ="$ROOT/rejected-segments"; RED="$ROOT/redundant-segments"
CK="$HOME/Projects/vesuvius-data/checkpoints/ink_9um"
NG="$HOME/.VC3D/remote_cache/s3/vesuvius-challenge-open-data/$SCROLL/representations/predictions/surfaces/$PRED.normal-grids"
mkdir -p "$SEGS" "$VOLS" "$INK" "$LOGS" "$REJ" "$RED" "$CTL"
RUN="$(date +%Y%m%d-%H%M%S)"; RLOG="$CTL/run-$RUN.log"
say() { echo "$(date '+%H:%M:%S') $*" | tee -a "$RLOG"; echo "$(date '+%Y-%m-%d %H:%M:%S') [v2 $RUN] $*" > "$CTL0/status.txt"; }
stop_requested() { [[ -e "$CTL0/SUSPEND" ]]; }
py() { ( cd "$HOME/Projects/villa/vesuvius" && uv run --extra models --with zarr python "$@" ); }

if stop_requested; then say "SUSPEND file present - not starting."; exit 0; fi
if [[ -e "$CTL0/RUNNING.pid" ]] && kill -0 "$(cat "$CTL0/RUNNING.pid")" 2>/dev/null; then
  echo "A search is already running (pid $(cat "$CTL0/RUNNING.pid")). Not starting a second one."; exit 0; fi
echo $$ > "$CTL0/RUNNING.pid"; trap 'rm -f "$CTL0/RUNNING.pid"' EXIT
command -v caffeinate >/dev/null && caffeinate -i -w $$ &

# First run: bring in the patches already confirmed by the texture gate.
if [[ -z "$(ls "$SEGS" 2>/dev/null)" ]]; then
  say "first run: bringing in confirmed patches as starting points"
  while read -r src name fibre; do
    [[ -n "$name" ]] || continue
    if [[ "$src" == "main" ]]; then S="$OLD/segments/$name"; V="$OLD/volumes/$name.zarr"; else S="$OLD/expansion-test/segments/$name"; V="$OLD/expansion-test/volumes/$name.zarr"; fi
    [[ -d "$S" && -d "$V" ]] || continue
    cp -R "$S" "$SEGS/"; ln -s "$V" "$VOLS/$name.zarr"
    for f in "$OLD/ink/${name}"_s*.tif; do [[ -f "$f" ]] && ln -s "$f" "$INK/"; done
  done < "$CTL/seed-patches.txt"
  py "$REPO/scripts/texture_gate.py" --batch "$VOLS" "$CTL" "$MIN_FIBRE" $(ls "$SEGS") > /dev/null 2>>"$RLOG"
  say "starting points: $(ls "$SEGS" | wc -l | tr -d ' ')"
fi

PARAMS="$ROOT/params.json"
cat > "$PARAMS" <<JSON
{ "mode": "expansion", "step_size": 20, "min_area_cm": 0.5, "generations": 50, "tgt_overlap_count": $OVERLAP,
  "thread_limit": 1, "normal_grid_path": "$NG", "voxelsize": 9.362 }
JSON
SCREEN="42:075000 43:050000"
grow_one() {
  nice -n 5 "$BIN/vc_grow_seg_from_seed" -v "$URL/representations/predictions/surfaces/$PRED.zarr" \
    -t "$SEGS" -p "$PARAMS" --rng-seed "$1" > "$LOGS/grow-$RUN-$1.log" 2>&1
}
render_one() {
  local name="$1"; [[ -d "$VOLS/$name.zarr" || -L "$VOLS/$name.zarr" ]] && return 0
  nice -n 5 "$BIN/vc_render_tifxyz" --volume "s3://vesuvius-challenge-open-data/$SCROLL/volumes/$VOL/" \
    --segmentation "$SEGS/$name" --zarr-output "$VOLS/$name.zarr" --scale 1 --group-idx 0 --num-slices 28 \
    --cache-gb 4 --voxel-size 9.362 --voxel-unit micrometer > "$LOGS/render-$name.log" 2>&1
}
ink_one() {
  local name="$1" seed="${2%%:*}" step="${2##*:}" o
  o="$INK/${name}_s${seed}_${step}.tif"; [[ -e "$o" ]] && return 0
  ( cd "$HOME/Projects/villa/vesuvius" && nice -n 5 uv run --extra models python -m vesuvius.ink_detection.inference.infer \
      "$VOLS/$name.zarr" "$CK/hybrid_3d2d-seed$seed/step-$step.pth" "$o" \
      --overlap 0.5 --blend-mode hann --batch-size 32 --device mps --direction both --no-compile ) > "${o%.tif}.log" 2>&1
}
export -f grow_one render_one ink_one
export BIN URL PRED SEGS PARAMS LOGS RUN VOLS SCROLL VOL INK CK
ink_all() {  # ink every kept patch that has none yet
  for name in $(ls "$SEGS"); do for c in $SCREEN; do
    [[ -e "$INK/${name}_s${c%%:*}_${c##*:}.tif" ]] || echo "$name $c"
  done; done | xargs -P "$IW" -L1 bash -c 'ink_one "$0" "$1"'
}
report() { py "$REPO/scripts/search_report.py" "$ROOT" "$CTL" 100000 >> "$RLOG" 2>&1 || say "report step failed (see $RLOG)"; }

say "start v2: up to $MAXP patches, $HOURS h, $GW grow workers, $IW ink workers, keep patches with fibre >= $MIN_FIBRE"
DEADLINE=$(( SECONDS + $(printf '%.0f' "$(echo "$HOURS * 3600" | bc -l)") ))
done_patches=0; kept_total=0; batch=0
while (( done_patches < MAXP )) && (( SECONDS < DEADLINE )); do
  if stop_requested; then say "SUSPEND file found - stopping after $done_patches patches."; break; fi
  batch=$((batch+1)); n=$GW; (( done_patches + n > MAXP )) && n=$(( MAXP - done_patches ))
  ls "$SEGS" | sort > "$ROOT/.before"
  say "batch $batch: growing $n patches from $(wc -l < "$ROOT/.before" | tr -d ' ') confirmed patches"
  base=$(( $(date +%s) % 1000000 * 100 ))
  seq 1 "$n" | awk -v b="$base" '{print b+$1}' | xargs -P "$GW" -I{} bash -c 'grow_one {}'
  ls "$SEGS" | sort > "$ROOT/.after"
  new="$(comm -13 "$ROOT/.before" "$ROOT/.after")"; count=$(echo "$new" | grep -c . || true)
  done_patches=$((done_patches+n))
  if (( count == 0 )); then say "batch $batch grew nothing (see $LOGS/grow-$RUN-*.log)"; continue; fi
  # Novelty check: a patch that mostly re-covers ground the confirmed patches
  # already cover is set aside before the costly render and ink steps. If the
  # check itself fails, every patch is kept (the behaviour before Dec 3, 9:30 pm).
  nout="$(py "$REPO/scripts/novelty.py" "$SEGS" "$MIN_NEW" $new 2>>"$RLOG" || true)"
  if [[ "$(echo "$nout" | head -1)" == "NOVELTY-OK" ]]; then
    novel="$(echo "$nout" | tail -n +2)"
    for name in $new; do
      if ! echo "$novel" | grep -qx "$name"; then mv "$SEGS/$name" "$RED/" 2>/dev/null; fi
    done
    ncount=$(echo "$novel" | grep -c . || true)
    say "batch $batch: $ncount of $count new patches cover new ground (at least ${MIN_NEW} of their area); the rest are set aside"
    new="$novel"; count=$ncount
    if (( count == 0 )); then continue; fi
  else
    say "batch $batch: novelty check did not run; keeping all $count patches"
  fi
  echo "$new" | xargs -P 4 -I{} bash -c 'render_one "{}"'
  good="$(py "$REPO/scripts/texture_gate.py" --batch "$VOLS" "$CTL" "$MIN_FIBRE" $new 2>>"$RLOG")"
  gcount=$(echo "$good" | grep -c . || true); kept_total=$((kept_total+gcount))
  for name in $new; do
    if ! echo "$good" | grep -qx "$name"; then mv "$SEGS/$name" "$REJ/" 2>/dev/null; rm -rf "$VOLS/$name.zarr"; fi
  done
  say "batch $batch: $gcount of $count new patches show papyrus fibre and are kept"
  if (( gcount > 0 )); then ink_all; report; fi
  say "batch $batch done: $done_patches grown this run, $kept_total kept; $(ls "$SEGS" | wc -l | tr -d ' ') confirmed patches in total"
done
ink_all; report
say "finished v2 run: $done_patches grown, $kept_total kept, in $((SECONDS/60)) min. Report: $CTL/report.csv, sheet: $CTL/top-sheet.jpg"
