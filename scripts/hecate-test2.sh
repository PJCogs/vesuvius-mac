#!/usr/bin/env bash
# Faster Hecate test. The first version read tiles with half-tile overlap over
# the whole of w035 and was heading for many hours on the Mac. This one uses a
# 14 mm square of w035 with known letters and reads tiles without overlap
# (4 times fewer tiles; a little rougher at tile edges, fine for scouting).
# Usage: bash hecate-test2.sh [number-of-0813-patches]     default 8
# Load: GPU busy for roughly 60-75 minutes with 8 patches (about 4 minutes per
#       patch per direction at the speed measured in the first run).
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
N="${1:-8}"; D="$HOME/Projects/vesuvius-data"; HD="$D/checkpoints/hecate"; OUT="$D/hecate-test"
V2="$D/search/PHerc0813/v2/volumes"; LIST="$HOME/Projects/vesuvius-mac/search/v2/depth2-patches.txt"
DEV="${DEV:-mps}"; mkdir -p "$OUT"
hecate() {  # $1 input  $2 output png  [$3 = --reverse]
  [[ -f "$2" ]] && return 0
  ( cd "$HOME/Projects/villa/vesuvius" && nice -n 5 uv run --extra models --with zarr python "$HD/hecate.py" \
      --checkpoint "$HD/hecate_9.6um.pth" --input "$1" --spacing-um 9.6 --output "$2" --device "$DEV" --batch-size 16 --stride 64 ${3:-} ) > "${2%.png}.log" 2>&1 \
    || { echo "   FAILED $(basename "$2"):"; tail -3 "${2%.png}.log" | cut -c1-250; return 1; }
}
echo "== $(date +%H:%M) w035 crop with known letters, forward then reversed"
start=$SECONDS
hecate "$D/control/w035_ours_crop.npy" "$OUT/w035crop_hecate.png" && echo "   forward ok ($(( SECONDS-start )) s)"
hecate "$D/control/w035_ours_crop.npy" "$OUT/w035crop_hecate_reverse.png" --reverse && echo "   reversed ok"
echo "== $(date +%H:%M) $N confirmed PHerc. 0813 patches, both directions"
head -n "$N" "$LIST" | while read -r name; do [[ -n "$name" ]] || continue
  hecate "$V2/$name.zarr" "$OUT/${name}_hecate.png" && hecate "$V2/$name.zarr" "$OUT/${name}_hecate_reverse.png" --reverse && echo "   $(date +%H:%M) $name ok"
done
echo "== $(date +%H:%M) done: $(ls "$OUT"/*.png 2>/dev/null | wc -l | tr -d ' ') images. Tell Claude: hecate test done."
