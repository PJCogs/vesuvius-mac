#!/bin/bash
# Test a trained model on the held-out segment w044 (never seen in training)
# and on w035 (seen in training), so the two can be compared.
# Usage: bash test-holdout.sh [run-name] [checkpoint-step]
# Load: heavy on the GPU for roughly 5-8 minutes, light otherwise.
set -uo pipefail
RUN_NAME="${1:-night1-4seg}"; STEP="${2:-060000}"
DATA="$HOME/Projects/vesuvius-data"; RUN="$DATA/train/runs/$RUN_NAME"
CK="$RUN/ckpt_$STEP.pth"; OUT="$RUN/test"; mkdir -p "$OUT"
[[ -f "$CK" ]] || { echo "Checkpoint not found: $CK"; exit 1; }
cd "$HOME/Projects/villa/vesuvius"
for seg in w044 w035; do
  Z="$DATA/ink-dataset/pherc0139/$seg/${seg}_9um.zarr"
  echo "== $(date +%H:%M) $seg"
  uv run --extra models python -m vesuvius.ink_detection.inference.infer \
    "$Z" "$CK" "$OUT/${seg}_pred_$STEP.tif" \
    --overlap 0.5 --blend-mode hann --batch-size 8 --device mps > "$OUT/${seg}_infer_$STEP.log" 2>&1 \
    && echo "   prediction: $OUT/${seg}_pred_$STEP.tif" \
    || { echo "   inference FAILED:"; tail -8 "$OUT/${seg}_infer_$STEP.log"; }
done
echo "== $(date +%H:%M) done. Tell Claude: test finished."
