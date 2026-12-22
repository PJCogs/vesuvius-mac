#!/bin/bash
# Re-test w044 with the 28 depth layers fed in reverse order.
# w044's labels look mirrored, which suggests its surface is seen from the back.
# Load: heavy on the GPU for roughly 3 minutes.
set -uo pipefail
RUN_NAME="${1:-night1-4seg}"; STEP="${2:-060000}"
DATA="$HOME/Projects/vesuvius-data"; RUN="$DATA/train/runs/$RUN_NAME"; OUT="$RUN/test"
cd "$HOME/Projects/villa/vesuvius"
echo "== $(date +%H:%M) w044, reverse direction"
uv run --extra models python -m vesuvius.ink_detection.inference.infer \
  "$DATA/ink-dataset/pherc0139/w044/w044_9um.zarr" "$RUN/ckpt_$STEP.pth" "$OUT/w044_rev_pred_$STEP.tif" \
  --overlap 0.5 --blend-mode hann --batch-size 8 --device mps --direction reverse > "$OUT/w044_rev_infer_$STEP.log" 2>&1 \
  && echo "   prediction: $OUT/w044_rev_pred_$STEP.tif" \
  || { echo "   inference FAILED:"; tail -8 "$OUT/w044_rev_infer_$STEP.log"; }
echo "== $(date +%H:%M) done. Tell Claude: reverse test finished."
