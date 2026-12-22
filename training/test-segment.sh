#!/bin/bash
# Run one checkpoint of a training run on one or more labelled segments.
# Usage: bash test-segment.sh <run-name> <checkpoint-step> <segment> [segment...]
# Load: heavy on the GPU, about 2-3 minutes per segment.
set -uo pipefail
RUN_NAME="$1"; STEP="$2"; shift 2
DATA="$HOME/Projects/vesuvius-data"; RUN="$DATA/train/runs/$RUN_NAME"
CK="$RUN/ckpt_$STEP.pth"; OUT="$RUN/test"; mkdir -p "$OUT"
[[ -f "$CK" ]] || { echo "Checkpoint not found: $CK"; exit 1; }
cd "$HOME/Projects/villa/vesuvius"
for seg in "$@"; do
  echo "== $(date +%H:%M) $seg"
  uv run --extra models python -m vesuvius.ink_detection.inference.infer \
    "$DATA/ink-dataset/pherc0139/$seg/${seg}_9um.zarr" "$CK" "$OUT/${seg}_pred_$STEP.tif" \
    --overlap 0.5 --blend-mode hann --batch-size 8 --device mps > "$OUT/${seg}_infer_$STEP.log" 2>&1 \
    && echo "   ok" || { echo "   inference FAILED:"; tail -8 "$OUT/${seg}_infer_$STEP.log"; }
done
echo "== $(date +%H:%M) done. Tell Claude: done."
