#!/usr/bin/env bash
# Is the Mac GPU the reason Hecate gave a checkerboard? Re-run the same small
# w035 square (known letters), same settings, on the CPU instead of the GPU.
# If the CPU picture shows letters and the GPU one does not, the GPU is at fault.
# Usage: bash hecate-cpu-check.sh
# Load: CPU busy on several cores; duration unknown (576 tiles; the script
#       prints progress every 100 tiles). No GPU use. Ctrl+C is safe.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
D="$HOME/Projects/vesuvius-data"; HD="$D/checkpoints/hecate"; OUT="$D/hecate-test"; O="$OUT/w035crop_hecate_reverse_cpu.png"
[[ -f "$O" ]] && { echo "Already done: $O. Tell Claude: cpu check done."; exit 0; }
echo "== $(date +%H:%M) Hecate on the CPU: w035 square, reversed, 576 tiles"
start=$SECONDS
( cd "$HOME/Projects/villa/vesuvius" && uv run --extra models --with zarr python "$HD/hecate.py" \
    --checkpoint "$HD/hecate_9.6um.pth" --input "$D/control/w035_ours_crop.npy" --spacing-um 9.6 --output "$O" \
    --device cpu --batch-size 8 --stride 64 --reverse ) 2>&1 | grep --line-buffered -E "patches|Error|error|Traceback" | sed 's/^/   /'
[[ -f "$O" ]] && echo "== $(date +%H:%M) done in $(( (SECONDS-start)/60 )) min $(( (SECONDS-start)%60 )) s. Tell Claude: cpu check done." \
  || echo "== no output was written. Tell Claude: cpu check failed, and paste the lines above."
