#!/bin/bash
# Test several earlier checkpoints of one run on the held-out segment w044,
# to see whether the model generalized better before it started memorizing.
# Usage: bash test-w044-checkpoints.sh [run-name] [steps...]
# Load: heavy on the GPU, about 2 minutes per checkpoint (about 10 minutes by default).
set -uo pipefail
RUN_NAME="${1:-night1-4seg}"; shift || true
STEPS=("$@"); [[ ${#STEPS[@]} -eq 0 ]] && STEPS=(004000 010000 020000 030000 044000)
DATA="$HOME/Projects/vesuvius-data"; RUN="$DATA/train/runs/$RUN_NAME"; OUT="$RUN/test"; mkdir -p "$OUT"
cd "$HOME/Projects/villa/vesuvius"
for STEP in "${STEPS[@]}"; do
  echo "== $(date +%H:%M) checkpoint $STEP"
  uv run --extra models python -m vesuvius.ink_detection.inference.infer \
    "$DATA/ink-dataset/pherc0139/w044/w044_9um.zarr" "$RUN/ckpt_$STEP.pth" "$OUT/w044_pred_$STEP.tif" \
    --overlap 0.5 --blend-mode hann --batch-size 8 --device mps > "$OUT/w044_infer_$STEP.log" 2>&1 \
    && echo "   ok" || { echo "   inference FAILED:"; tail -8 "$OUT/w044_infer_$STEP.log"; }
done
echo "== $(date +%H:%M) done. Tell Claude: checkpoint test finished."
