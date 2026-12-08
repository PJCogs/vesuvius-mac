#!/usr/bin/env bash
# Depth test on 8 PHerc. 0125 patches that show ink-like marks: each is rendered again as a thick
# 64-layer stack and reader-v3 reads a 17-layer window at 9 depths, both directions. Shows at which
# depth the marks are sharpest, and whether they are a thin layer (as ink is) or run through the sheet.
# Usage: bash depth-0125.sh [workers]   default 2
# Load: about 10 min of rendering (CPU, light), then GPU for roughly 40-70 min (estimate). Ctrl+C is safe; reruns skip finished work.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
W="${1:-2}"; SCROLL="PHerc0125"; VOL="20250821151825-9.362um-1.2m-113keV-masked.zarr"
BIN="$HOME/Projects/villa/volume-cartographer/build-macos/bin"
ROOT="$HOME/Projects/vesuvius-data/scout/$SCROLL"; OUT="$ROOT/depth"
LIST="$HOME/Projects/vesuvius-mac/search/scout/PHerc0125/depth-patches.txt"
CK="$HOME/Projects/vesuvius-data/checkpoints/reader-v3/reader-v3.pth"
mkdir -p "$OUT/volumes" "$OUT/ink" "$OUT/logs"
echo "== $(date +%H:%M) rendering $(grep -c . "$LIST") confirmed patches as 64-layer stacks"
while read -r name; do
  [[ -n "$name" ]] || continue
  [[ -d "$OUT/volumes/$name.zarr/0" ]] && continue
  nice -n 5 "$BIN/vc_render_tifxyz" --volume "s3://vesuvius-challenge-open-data/$SCROLL/volumes/$VOL/" \
    --segmentation "$ROOT/segments/$name" --zarr-output "$OUT/volumes/$name.zarr" --scale 1 --group-idx 0 --num-slices 64 \
    --cache-gb 4 --voxel-size 9.362 --voxel-unit micrometer > "$OUT/logs/render-$name.log" 2>&1 || echo "   render FAILED for $name"
  echo "   $name: $(du -sh "$OUT/volumes/$name.zarr" 2>/dev/null | cut -f1)"
done < "$LIST"
run_one() {  # $1 name  $2 window start
  local o="$OUT/ink/${1}_start$(printf %02d "$2").tif"; [[ -f "$o" ]] && return 0
  ( cd "$HOME/Projects/villa/vesuvius" && nice -n 5 uv run --extra models python -m vesuvius.ink_detection.inference.infer \
      "$OUT/volumes/$1.zarr" "$CK" "$o" --overlap 0.5 --blend-mode hann --batch-size 16 --device mps \
      --layer-start "$2" --layer-end "$(( $2 + 17 ))" --direction both --no-compile ) > "${o%.tif}.log" 2>&1 \
    || echo "   FAILED: $1 start $2"
}
export -f run_one; export OUT CK
echo "== $(date +%H:%M) reader-v3 at 9 depths, both directions"
while read -r name; do [[ -n "$name" ]] || continue
  for s in 0 6 12 18 23 28 34 40 47; do echo "$name $s"; done
done < "$LIST" | xargs -P "$W" -L1 bash -c 'run_one "$0" "$1"'
echo "== $(date +%H:%M) done: $(ls "$OUT/ink"/*.tif 2>/dev/null | wc -l | tr -d ' ') images. Tell Claude: depth test done."
