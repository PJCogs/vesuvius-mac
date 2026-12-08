#!/usr/bin/env bash
# reader-v3 (our own run, half-overlapping tiles) on the six published PHerc. 0800 segments,
# both depth directions. The organizers' own reader-v3 pictures of these segments are blurry
# bands; this checks whether our sharper setting resolves them into anything.
# Usage: bash reader-0800.sh
# Load: GPU (shared with any other GPU job), light CPU. About 1-2 minutes per segment; about 10-15 minutes in all (estimate).
# Stop: Ctrl+C is safe; finished segments are skipped next time.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
D="$HOME/Projects/vesuvius-data"; CK="$D/checkpoints/reader-v3/reader-v3.pth"; OUT="$D/pherc0800/reader3"; mkdir -p "$OUT"
[[ -f "$CK" ]] || { echo "reader-v3.pth not found"; exit 1; }
for v in "$D"/pherc0800/volumes/*.zarr; do
  s=$(basename "$v" .zarr); o="$OUT/${s}_reader3.tif"
  [[ -f "$o" && -f "${o%.tif}_reverse.tif" ]] && { echo "== $s already done"; continue; }
  echo "== $(date +%H:%M) $s"; t=$SECONDS
  ( cd "$HOME/Projects/villa/vesuvius" && uv run --extra models python -m vesuvius.ink_detection.inference.infer \
      "$v" "$CK" "$o" --overlap 0.5 --blend-mode hann --batch-size 16 --device mps --direction both --no-compile ) > "${o%.tif}.log" 2>&1 \
    && echo "   done in $((SECONDS-t)) s" || echo "   FAILED: see ${o%.tif}.log"
done
echo "== $(date +%H:%M) finished. Tell Claude: reader 0800 done."
