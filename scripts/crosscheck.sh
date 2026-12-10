#!/usr/bin/env bash
# Cross-check chosen scout patches of any scroll with the other three ink models:
#   the standard model (two versions) and dense_native in both depth directions (about 3 min per patch),
#   and Hecate in the one direction named for each patch (about 15 min per patch).
# Usage: bash crosscheck.sh <scroll> <patch-suffix>:<fwd|rev> [<patch-suffix>:<fwd|rev> ...]
#   e.g. bash crosscheck.sh PHerc0257 210095304077:rev 210095047034:rev
# Load: GPU busy, light CPU. Ctrl+C is safe; finished pictures are skipped on a rerun.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
SCROLL="${1:?usage: crosscheck.sh <scroll> <suffix>:<fwd|rev> ...}"; shift
D="$HOME/Projects/vesuvius-data"; R="$D/scout/$SCROLL"; V="$HOME/Projects/villa/vesuvius"; OUT="$R/crosscheck"; mkdir -p "$OUT"
HD="$D/checkpoints/hecate"
fast() {  # patch tag checkpoint
  local o="$OUT/$1_$2.tif"; [[ -f "$o" && -f "${o%.tif}_reverse.tif" ]] && return
  ( cd "$V" && uv run --extra models python -m vesuvius.ink_detection.inference.infer "$R/volumes/$1.zarr" "$3" "$o" \
      --overlap 0.5 --blend-mode hann --batch-size 32 --device mps --direction both --no-compile ) > "${o%.tif}.log" 2>&1 \
    && echo "   ${1: -12} $2 done" || echo "   FAILED ${1: -12} $2 (see ${o%.tif}.log)"
}
LIST=()
for a in "$@"; do
  p="$(ls "$R/segments" | grep "${a%%:*}\$" | head -1)"; [[ -n "$p" ]] || { echo "no patch ending in ${a%%:*}"; continue; }
  LIST+=("$p:${a##*:}")
done
echo "== $(date +%H:%M) standard model and dense_native on ${#LIST[@]} patches"
for e in "${LIST[@]}"; do p="${e%%:*}"
  fast "$p" s42 "$D/checkpoints/ink_9um/hybrid_3d2d-seed42/step-075000.pth"
  fast "$p" s43 "$D/checkpoints/ink_9um/hybrid_3d2d-seed43/step-050000.pth"
  fast "$p" dn  "$D/checkpoints/dense-native/dense_native_016000.pth"
done
echo "== $(date +%H:%M) Hecate"
for e in "${LIST[@]}"; do p="${e%%:*}"; dir="${e##*:}"
  o="$OUT/${p}_hecate_${dir}.png"; [[ -f "$o" ]] && continue; flag=""; [[ "$dir" == rev ]] && flag="--reverse"; s=$SECONDS
  ( cd "$V" && uv run --extra models --with zarr python "$HD/hecate.py" --checkpoint "$HD/hecate_9.6um.pth" --input "$R/volumes/$p.zarr" \
      --spacing-um 9.6 --output "$o" --device mps --batch-size 32 --stride 32 $flag ) > "${o%.png}.log" 2>&1
  [[ -f "$o" ]] && echo "   $(date +%H:%M) Hecate ${p: -12} $dir done in $(( (SECONDS-s)/60 )) min" || echo "   Hecate FAILED ${p: -12}"
done
echo "== $(date +%H:%M) finished. Tell Claude: crosscheck $SCROLL done."
