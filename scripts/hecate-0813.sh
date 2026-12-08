#!/usr/bin/env bash
# Hecate (the third ink model) on the 10 most interesting confirmed PHerc. 0813 patches,
# both depth directions, tiles overlapping by half (the setting that worked on known letters).
# Patch list: search/v2/hecate-patches.txt (reader-v3's strongest + the most fibre).
# Usage: bash hecate-0813.sh [hours]        default: stop starting new work after 8 hours
# Load: GPU busy, light CPU. About 15 minutes per picture, 20 pictures: about 5 hours (estimate).
# Stop: Ctrl+C is safe; finished pictures are kept and skipped next time.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
HOURS="${1:-8}"; END=$(( $(date +%s) + HOURS*3600 ))
D="$HOME/Projects/vesuvius-data"; HD="$D/checkpoints/hecate"; ROOT="$D/search/PHerc0813/v2"; OUT="$ROOT/ink-hecate"; V="$HOME/Projects/villa/vesuvius"
LIST="$HOME/Projects/vesuvius-mac/search/v2/hecate-patches.txt"; mkdir -p "$OUT"
command -v caffeinate >/dev/null && caffeinate -i -w $$ &
n=$(grep -c . "$LIST"); k=0
echo "== $(date +%H:%M) Hecate on $n patches, both directions"
while read -r p; do
  [[ -z "$p" ]] && continue
  for dir in reverse forward; do
    o="$OUT/${p}_hecate_${dir}.png"; k=$((k+1))
    [[ -f "$o" ]] && { echo "   $k/$((n*2)) already done"; continue; }
    (( $(date +%s) > END )) && { echo "== time limit reached"; break 2; }
    flag=""; [[ $dir == reverse ]] && flag="--reverse"; s=$SECONDS
    ( cd "$V" && uv run --extra models --with zarr python "$HD/hecate.py" --checkpoint "$HD/hecate_9.6um.pth" \
        --input "$ROOT/volumes/$p.zarr" --spacing-um 9.6 --output "$o" --device mps --batch-size 32 --stride 32 $flag ) > "${o%.png}.log" 2>&1
    [[ -f "$o" ]] && echo "   $(date +%H:%M) $k/$((n*2)) done in $(( (SECONDS-s)/60 )) min: ${p: -12} $dir" || echo "   $k/$((n*2)) FAILED: see ${o%.png}.log"
  done
done < "$LIST"
echo "== $(date +%H:%M) finished: $(ls "$OUT"/*.png 2>/dev/null | wc -l | tr -d ' ') of $((n*2)) pictures. Tell Claude: hecate 0813 done."
