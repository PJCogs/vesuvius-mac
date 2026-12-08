#!/usr/bin/env bash
# Try "Hecate", the Vesuvius Challenge team's newer ink model (official
# scrollprize account on Hugging Face). A community benchmark found it beats the
# ink_9um model we have been using on every labelled test segment.
#  1. downloads hecate.py and hecate_9.6um.pth (523 MB) from huggingface.co/scrollprize/hecate
#  2. sanity check on our own render of w035 (known letters), both depth directions
#  3. the same 8 confirmed PHerc. 0813 patches, both depth directions
# Usage: bash hecate-test.sh
# Load: a 523 MB download, then GPU use. Speed on a Mac is unknown: the first
#       step prints how long one direction of w035 takes, which sizes the rest.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
D="$HOME/Projects/vesuvius-data"; HD="$D/checkpoints/hecate"; OUT="$D/hecate-test"
V2="$D/search/PHerc0813/v2/volumes"; LIST="$HOME/Projects/vesuvius-mac/search/v2/depth2-patches.txt"
mkdir -p "$HD" "$OUT"
echo "== $(date +%H:%M) downloading Hecate (523 MB, skipped if already here)"
[[ -f "$HD/hecate_9.6um.pth" && -f "$HD/hecate.py" ]] || uvx --from huggingface_hub hf download scrollprize/hecate hecate.py hecate_9.6um.pth --local-dir "$HD" 2>&1 | tail -2
[[ -f "$HD/hecate_9.6um.pth" && -f "$HD/hecate.py" ]] || { echo "Download failed. Tell Claude: hecate download failed."; exit 1; }
echo "   size: $(du -h "$HD/hecate_9.6um.pth" | cut -f1)"
DEV="${DEV:-mps}"
hecate() {  # $1 zarr  $2 output png  [$3 = --reverse]
  [[ -f "$2" ]] && return 0
  ( cd "$HOME/Projects/villa/vesuvius" && nice -n 5 uv run --extra models --with zarr python "$HD/hecate.py" \
      --checkpoint "$HD/hecate_9.6um.pth" --input "$1" --spacing-um 9.6 --output "$2" --device "$DEV" --batch-size 16 ${3:-} ) > "${2%.png}.log" 2>&1
}
echo "== $(date +%H:%M) sanity check on our render of w035, forward (device: $DEV)"
start=$SECONDS
if ! hecate "$D/control/w035_ours.zarr" "$OUT/w035_ours_hecate.png"; then
  echo "   failed on $DEV:"; tail -4 "$OUT/w035_ours_hecate.log" | cut -c1-300
  if [[ "$DEV" == "mps" ]]; then
    echo "   retrying on the CPU (slower)"; DEV=cpu; rm -f "$OUT/w035_ours_hecate.partial"
    hecate "$D/control/w035_ours.zarr" "$OUT/w035_ours_hecate.png" || { echo "   failed on the CPU too:"; tail -4 "$OUT/w035_ours_hecate.log" | cut -c1-300; echo "Tell Claude: hecate failed, and paste the lines above."; exit 1; }
  else echo "Tell Claude: hecate failed, and paste the lines above."; exit 1; fi
fi
echo "   ok on $DEV: one direction of w035 took $(( (SECONDS-start)/60 )) min $(( (SECONDS-start)%60 )) s"
echo "== $(date +%H:%M) w035, reversed"
hecate "$D/control/w035_ours.zarr" "$OUT/w035_ours_hecate_reverse.png" --reverse && echo "   ok" || { echo "   failed:"; tail -3 "$OUT/w035_ours_hecate_reverse.log" | cut -c1-300; }
echo "== $(date +%H:%M) 8 confirmed PHerc. 0813 patches, both directions"
while read -r name; do [[ -n "$name" ]] || continue
  hecate "$V2/$name.zarr" "$OUT/${name}_hecate.png" && hecate "$V2/$name.zarr" "$OUT/${name}_hecate_reverse.png" --reverse && echo "   $name ok" || { echo "   $name failed:"; tail -2 "$OUT/${name}_hecate.log" | cut -c1-200; }
done < "$LIST"
echo "== $(date +%H:%M) done: $(ls "$OUT"/*.png 2>/dev/null | wc -l | tr -d ' ') images on $DEV. Tell Claude: hecate test done."
