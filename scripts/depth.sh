#!/usr/bin/env bash
# Depth test for chosen scout patches of any scroll: each is rendered again as a thick 64-layer stack
# and reader-v3 reads a 17-layer window at 9 depths, both directions. Ink is a thin layer: its marks
# should be sharpest at one depth and fade either side.
# Usage: bash depth.sh <scroll> <patch-suffix> [<patch-suffix> ...]     e.g. bash depth.sh PHerc0257 210095304077 210095047034
# Load: light CPU for rendering (about 1-2 min per patch), then GPU for about 10 min per patch (estimate). Ctrl+C is safe; reruns skip finished work.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
SCROLL="${1:?usage: depth.sh <scroll> <patch-suffix> ...}"; shift
REPO="$HOME/Projects/vesuvius-mac"; LISTING="$(ls -t "$REPO"/notes/predictions-s3-*.txt | head -1)"
VOL="$(awk -v s="=================== $SCROLL" '$0==s{f=1;next} /^=====/{f=0} f' "$LISTING" | grep -o '[0-9]*-[0-9.]*um-[^ ]*-masked\.zarr/' | head -1 | sed 's/\/$//')"
VOX="$(echo "$VOL" | sed -E 's/^[0-9]+-([0-9.]+)um.*/\1/')"; [[ -n "$VOL" ]] || { echo "scroll not found in listing"; exit 1; }
BIN="$HOME/Projects/villa/volume-cartographer/build-macos/bin"; ROOT="$HOME/Projects/vesuvius-data/scout/$SCROLL"; OUT="$ROOT/depth"
CK="$HOME/Projects/vesuvius-data/checkpoints/reader-v3/reader-v3.pth"; mkdir -p "$OUT/volumes" "$OUT/ink" "$OUT/logs"
NAMES=(); for a in "$@"; do p="$(ls "$ROOT/segments" | grep "$a\$" | head -1)"; [[ -n "$p" ]] && NAMES+=("$p") || echo "no patch ending in $a"; done
echo "== $(date +%H:%M) rendering ${#NAMES[@]} patches as 64-layer stacks"
for name in "${NAMES[@]}"; do
  [[ -d "$OUT/volumes/$name.zarr/0" ]] || nice -n 5 "$BIN/vc_render_tifxyz" --volume "s3://vesuvius-challenge-open-data/$SCROLL/volumes/$VOL/" \
    --segmentation "$ROOT/segments/$name" --zarr-output "$OUT/volumes/$name.zarr" --scale 1 --group-idx 0 --num-slices 64 \
    --cache-gb 4 --voxel-size "$VOX" --voxel-unit micrometer > "$OUT/logs/render-$name.log" 2>&1 || echo "   render FAILED for $name"
  echo "   ${name: -12}: $(du -sh "$OUT/volumes/$name.zarr" 2>/dev/null | cut -f1)"
done
echo "== $(date +%H:%M) reader-v3 at 9 depths, both directions"
for name in "${NAMES[@]}"; do for s in 0 6 12 18 23 28 34 40 47; do
  o="$OUT/ink/${name}_start$(printf %02d "$s").tif"; [[ -f "$o" ]] && continue
  ( cd "$HOME/Projects/villa/vesuvius" && nice -n 5 uv run --extra models python -m vesuvius.ink_detection.inference.infer \
      "$OUT/volumes/$name.zarr" "$CK" "$o" --overlap 0.5 --blend-mode hann --batch-size 16 --device mps \
      --layer-start "$s" --layer-end "$(( s + 17 ))" --direction both --no-compile ) > "${o%.tif}.log" 2>&1 || echo "   FAILED: ${name: -12} start $s"
done; echo "   $(date +%H:%M) ${name: -12} done"; done
echo "== $(date +%H:%M) done: $(ls "$OUT/ink"/*.tif 2>/dev/null | wc -l | tr -d ' ') images. Tell Claude: depth $SCROLL done."
