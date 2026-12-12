#!/usr/bin/env bash
# Sharper combined picture for chosen patches: four ink models (reader-v3, standard model seeds 42 and 43,
# dense_native) each read the patch at five depths around the ink layer, with finer tile overlap (0.75)
# and mirror averaging, in the one direction that showed ink. Claude then combines the 20 pictures.
# Needs the 64-layer stack that depth.sh made for the patch (run depth.sh first if it is missing).
# Usage: bash ensemble.sh <scroll> <patch-suffix>:<fwd|rev>:<peak-start> ...
#   e.g. bash ensemble.sh PHerc0257 210215935698:rev:22 210095304077:rev:22
# Load: GPU plus light CPU. Duration unknown for these settings: the first picture prints its time, and
#   the whole job is 20 pictures per patch. Ctrl+C is safe; reruns skip finished pictures.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
SCROLL="${1:?usage: ensemble.sh <scroll> <suffix>:<fwd|rev>:<peak-start> ...}"; shift
D="$HOME/Projects/vesuvius-data"; R="$D/scout/$SCROLL"; V="$HOME/Projects/villa/vesuvius"; C="$D/checkpoints"
command -v caffeinate >/dev/null && caffeinate -i -w $$ &
run() {  # volume checkpoint output direction start mirror(0/1)
  local extra=(); [[ "$6" == 1 ]] && extra=(--tta-mirror)
  ( cd "$V" && nice -n 5 uv run --extra models python -m vesuvius.ink_detection.inference.infer "$1" "$2" "$3" \
      --overlap 0.75 --blend-mode hann --batch-size 16 --device mps --direction "$4" \
      --layer-start "$5" --layer-end "$(( $5 + 17 ))" --no-compile ${extra[@]+"${extra[@]}"} ) > "${3%.tif}.log" 2>&1
}
MIRROR=1; FIRST=1
for a in "$@"; do
  IFS=: read -r suf dir peak <<< "$a"; [[ "$dir" == rev ]] && DIRN=reverse || DIRN=forward
  p="$(ls "$R/segments" | grep "$suf\$" | head -1)"; [[ -n "$p" ]] || { echo "no patch ending in $suf"; continue; }
  vol="$R/depth/volumes/$p.zarr"; [[ -d "$vol/0" ]] || { echo "no 64-layer stack for $suf: run depth.sh $SCROLL $suf first"; continue; }
  OUT="$R/ensemble/$p"; mkdir -p "$OUT"; echo "== $(date +%H:%M) ${p: -12} ($DIRN, depths around $peak)"
  for m in "reader3:$C/reader-v3/reader-v3.pth" "s42:$C/ink_9um/hybrid_3d2d-seed42/step-075000.pth" "s43:$C/ink_9um/hybrid_3d2d-seed43/step-050000.pth" "dn:$C/dense-native/dense_native_016000.pth"; do
    tag="${m%%:*}"; ck="${m#*:}"
    for off in -6 -3 0 3 6; do
      s=$(( peak + off )); (( s < 0 )) && s=0; (( s > 47 )) && s=47
      o="$OUT/${tag}_s$(printf %02d "$s").tif"; ls "$OUT/${tag}_s$(printf %02d "$s")"*.tif >/dev/null 2>&1 && continue
      t=$SECONDS
      if ! run "$vol" "$ck" "$o" "$DIRN" "$s" "$MIRROR"; then
        if [[ "$MIRROR" == 1 ]]; then echo "   mirror averaging failed on this Mac; continuing without it"; MIRROR=0
          run "$vol" "$ck" "$o" "$DIRN" "$s" 0 || echo "   FAILED $tag start $s (see ${o%.tif}.log)"
        else echo "   FAILED $tag start $s (see ${o%.tif}.log)"; fi
      fi
      if [[ "$FIRST" == 1 ]]; then FIRST=0; echo "   first picture took $(( SECONDS - t )) s; expect roughly $(( (SECONDS - t) * 20 * $# / 60 )) min in total"; fi
    done; echo "   $(date +%H:%M) $tag done"
  done
done
echo "== $(date +%H:%M) finished: $(ls "$R"/ensemble/*/*.tif 2>/dev/null | wc -l | tr -d ' ') pictures. Tell Claude: ensemble $SCROLL done."
