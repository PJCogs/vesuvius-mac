#!/usr/bin/env bash
# Cross-check three stroke-like PHerc. 0125 patches (zigzag strokes, long stroke, branching figure) with two other ink models:
#   the standard model (two versions, both depth directions) and Hecate (the direction reader-v3 responded in).
# If independent models light up the same marks, that is evidence for ink; if not, evidence against.
# Usage: bash crosscheck-0125.sh
# Load: GPU busy, light CPU. About 10 minutes for the standard model, then about 15 minutes per Hecate picture (3 pictures): about 55 minutes in all (estimate).
# Stop: Ctrl+C is safe; finished pictures are skipped next time.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
D="$HOME/Projects/vesuvius-data"; R="$D/scout/PHerc0125"; V="$HOME/Projects/villa/vesuvius"; OUT="$R/crosscheck"; mkdir -p "$OUT"
CK="$D/checkpoints/ink_9um"; HD="$D/checkpoints/hecate"
A=auto_grown_20261207181116718; B=auto_grown_20261208003634549; T=auto_grown_20261207190310116
echo "== $(date +%H:%M) standard model on 3 patches"
for p in $A $B $T; do for c in 42:075000 43:050000; do
  o="$OUT/${p}_s${c%%:*}.tif"; [[ -f "$o" ]] && continue
  ( cd "$V" && uv run --extra models python -m vesuvius.ink_detection.inference.infer "$R/volumes/$p.zarr" \
      "$CK/hybrid_3d2d-seed${c%%:*}/step-${c##*:}.pth" "$o" --overlap 0.5 --blend-mode hann --batch-size 32 --device mps --direction both --no-compile ) > "${o%.tif}.log" 2>&1 \
    && echo "   ${p: -12} seed ${c%%:*} done" || echo "   FAILED ${p: -12} seed ${c%%:*}"
done; done
hec() {  # patch flag tag
  local o="$OUT/$1_hecate_$3.png"; [[ -f "$o" ]] && return; local s=$SECONDS
  ( cd "$V" && uv run --extra models --with zarr python "$HD/hecate.py" --checkpoint "$HD/hecate_9.6um.pth" --input "$R/volumes/$1.zarr" \
      --spacing-um 9.6 --output "$o" --device mps --batch-size 32 --stride 32 $2 ) > "${o%.png}.log" 2>&1
  [[ -f "$o" ]] && echo "   $(date +%H:%M) Hecate ${1: -12} $3 done in $(( (SECONDS-s)/60 )) min" || echo "   Hecate FAILED ${1: -12}"
}
echo "== $(date +%H:%M) Hecate on 3 patches"
hec $A "" forward; hec $B "" forward; hec $T "" forward
echo "== $(date +%H:%M) finished. Tell Claude: crosscheck 2 done."
