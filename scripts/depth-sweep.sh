#!/usr/bin/env bash
# Depth-offset test. The ink model reads a 17-layer window out of each 28-layer
# render. By default it takes the middle 17. This script slides that window
# toward the front and back of the sheet to see whether ink shows up at a
# different depth than the predicted surface.
#   Part A: w035 control (known letters) - how fast does a wrong depth hide ink?
#   Part B: the top PHerc. 0813 search patches at four window positions.
# Usage: bash depth-sweep.sh [number-of-patches] [workers]     defaults: 12, 2
# Load: moderate to heavy on the GPU for roughly 30-40 minutes; light on the CPU.
set -uo pipefail
export PATH="/opt/homebrew/bin:$HOME/.local/bin:/usr/bin:/bin:$PATH"
N="${1:-12}"; W="${2:-2}"
D="$HOME/Projects/vesuvius-data"; CTL="$HOME/Projects/vesuvius-mac/search"
CK="$D/checkpoints/ink_9um/hybrid_3d2d-seed42/step-075000.pth"
ROOT="$D/search/PHerc0813"; OUT="$ROOT/depth"; COUT="$D/search/control-w035/depth"
mkdir -p "$OUT" "$COUT"
run_one() {  # $1 zarr  $2 output tif  $3 window start  $4 direction
  [[ -f "$2" ]] && return 0
  ( cd "$HOME/Projects/villa/vesuvius" && nice -n 5 uv run --extra models python -m vesuvius.ink_detection.inference.infer \
      "$1" "$CK" "$2" --overlap 0.5 --blend-mode hann --batch-size 16 --device mps \
      --layer-start "$3" --layer-end "$(( $3 + 17 ))" --direction "$4" --no-compile ) > "${2%.tif}.log" 2>&1 \
    || echo "   FAILED: $2 (see ${2%.tif}.log)"
}
export -f run_one; export CK
echo "== $(date +%H:%M) Part A: w035 control, 5 window positions"
for s in 0 3 5 8 11; do
  run_one "$D/ink-dataset/pherc0139/w035/w035_9um.zarr" "$COUT/w035_start$(printf %02d $s).tif" "$s" forward
  echo "   window $s-$((s+16)) done"
done
echo "== $(date +%H:%M) Part B: top $N search patches, 4 window positions, both directions"
awk -F, 'NR>1 && $6>0.05 {print $1}' "$CTL/report.csv" | head -n "$N" > "$OUT/patches.txt"
while read -r name; do
  [[ -d "$ROOT/volumes/$name.zarr" ]] || { echo "   (volume missing for $name, skipped)" >&2; continue; }
  for s in 0 3 8 11; do echo "$ROOT/volumes/$name.zarr $OUT/${name}_start$(printf %02d $s).tif $s both"; done
done < "$OUT/patches.txt" | xargs -P "$W" -L1 bash -c 'run_one "$0" "$1" "$2" "$3"'
echo "== $(date +%H:%M) done: $(ls "$OUT"/*.tif 2>/dev/null | wc -l | tr -d ' ') patch images, $(ls "$COUT"/*.tif 2>/dev/null | wc -l | tr -d ' ') control images. Tell Claude: done."
