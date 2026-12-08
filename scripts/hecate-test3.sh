#!/usr/bin/env bash
# Hecate with proper tile overlap on known letters (PHerc. 0139 w035, same square as before).
#   A: our own render, reversed, tiles overlapping by half (stride 32)
#   B: the organizers' render of the same square, their layer order, stride 32
# A tells us whether the checkerboard was only the missing overlap; B shows the best Hecate can do.
# Usage: bash hecate-test3.sh
# Load: GPU busy, light CPU. About 10 minutes per part (estimate from 4 tiles/s; 2,209 tiles each).
# Stop: Ctrl+C is safe; finished parts are kept and skipped next time.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
D="$HOME/Projects/vesuvius-data"; HD="$D/checkpoints/hecate"; OUT="$D/hecate-test"; V="$HOME/Projects/villa/vesuvius"
ORG="$D/control/w035_org_crop.npy"
if [[ ! -f "$ORG" ]]; then
  echo "== $(date +%H:%M) cutting the same square out of the organizers' render"
  ( cd "$V" && uv run --extra models --with zarr python - "$D/ink-dataset/pherc0139/w035/w035_9um.zarr" "$ORG" <<'PY'
import sys, zarr, numpy as np
a = zarr.open(sys.argv[1], mode="r")["0"]
np.save(sys.argv[2], np.asarray(a[:, 900:2400, 1500:3000])); print("   saved", a.shape, "->", sys.argv[2])
PY
  ) || { echo "could not cut the square. Tell Claude."; exit 1; }
fi
run() {  # name input extra-flag
  local o="$OUT/$1.png"
  [[ -f "$o" ]] && { echo "== $1 already done"; return; }
  echo "== $(date +%H:%M) $1"; local s=$SECONDS
  ( cd "$V" && uv run --extra models --with zarr python "$HD/hecate.py" --checkpoint "$HD/hecate_9.6um.pth" \
      --input "$2" --spacing-um 9.6 --output "$o" --device mps --batch-size 32 --stride 32 $3 ) 2>&1 \
      | grep --line-buffered -E "patches|rror|Traceback" | sed 's/^/   /'
  [[ -f "$o" ]] && echo "   done in $(( (SECONDS-s)/60 )) min $(( (SECONDS-s)%60 )) s" || echo "   NO OUTPUT for $1"
}
run w035crop_hecate_reverse_s32 "$D/control/w035_ours_crop.npy" "--reverse"
run w035crop_org_hecate_s32     "$ORG" ""
run w035crop_org_hecate_reverse_s32 "$ORG" "--reverse"
echo "== $(date +%H:%M) finished. Tell Claude: hecate test 3 done."
