#!/usr/bin/env bash
# Run the reader-v3 ink model over every confirmed PHerc. 0813 patch, both depth
# directions, best patches (most fibre) first. Finished patches are skipped, so
# it can be stopped and restarted freely.
# Usage: bash reader-all.sh [workers] [hours]        defaults: 3 workers, 6 hours
# Stop:  Ctrl+C, or touch ~/Projects/vesuvius-mac/search/SUSPEND (stops within a minute or two)
# Load:  GPU busy throughout; light CPU. About 4 hours for ~580 patches with 3 workers (estimate).
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
W="${1:-3}"; HOURS="${2:-6}"
D="$HOME/Projects/vesuvius-data"; ROOT="$D/search/PHerc0813/v2"; CTL="$HOME/Projects/vesuvius-mac/search"
CK="$D/checkpoints/reader-v3/reader-v3.pth"; OUT="$ROOT/ink-reader3"; mkdir -p "$OUT"
[[ -f "$CK" ]] || { echo "reader-v3.pth not found. Run reader-v3-test.sh first."; exit 1; }
[[ -e "$CTL/SUSPEND" ]] && { echo "SUSPEND file present - not starting."; exit 0; }
command -v caffeinate >/dev/null && caffeinate -i -w $$ &
END=$(( $(date +%s) + $(printf '%.0f' "$(echo "$HOURS * 3600" | bc -l)") ))
one() {  # $1 name
  local o="$OUT/${1}_reader3.tif"
  [[ -f "$o" && -f "${o%.tif}_reverse.tif" ]] && return 0
  [[ -e "$CTL/SUSPEND" ]] && return 0
  (( $(date +%s) > END )) && return 0
  ( cd "$HOME/Projects/villa/vesuvius" && nice -n 5 uv run --extra models python -m vesuvius.ink_detection.inference.infer \
      "$ROOT/volumes/$1.zarr" "$CK" "$o" --overlap 0.5 --blend-mode hann --batch-size 16 --device mps --direction both --no-compile ) > "${o%.tif}.log" 2>&1 \
    || echo "   FAILED: $1 (see ${o%.tif}.log)"
}
export -f one; export OUT CTL END ROOT CK
# patch order: most fibre first (texture.csv), limited to patches still confirmed
LIST="$OUT/order.txt"
sort -t, -k2,2 -nr "$CTL/v2/texture.csv" | cut -d, -f1 | while read -r n; do [[ -d "$ROOT/segments/$n" ]] && echo "$n"; done > "$LIST"
total=$(grep -c . "$LIST"); have=$(ls "$OUT"/*_reader3_reverse.tif 2>/dev/null | wc -l | tr -d ' ')
echo "== $(date +%H:%M) reader-v3 over $total confirmed patches ($have already done), $W workers, up to $HOURS h"
( while sleep 600; do echo "   $(date +%H:%M) $(ls "$OUT"/*_reader3_reverse.tif 2>/dev/null | wc -l | tr -d ' ') of $total done"; done ) & PROG=$!
trap 'kill $PROG 2>/dev/null' EXIT
xargs -P "$W" -I{} bash -c 'one {}' < "$LIST"
kill $PROG 2>/dev/null
echo "== $(date +%H:%M) stopped: $(ls "$OUT"/*_reader3_reverse.tif 2>/dev/null | wc -l | tr -d ' ') of $total patches done. Tell Claude: reader run done."
