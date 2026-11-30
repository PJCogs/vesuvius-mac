#!/usr/bin/env bash
# Positive control: run the two screening checkpoints, both directions, on
# w035 of PHerc. 0139, a segment where the model is known to show letters, and
# score it the same way as the search patches. Shows what "letters present"
# looks like in report.csv terms. Load: light (2 GPU runs, a few minutes).
set -uo pipefail
export PATH="/opt/homebrew/bin:$HOME/.local/bin:/usr/bin:/bin:$PATH"
D="$HOME/Projects/vesuvius-data"; R="$D/search/control-w035"; mkdir -p "$R/ink"
Z="$D/ink-dataset/pherc0139/w035/w035_9um.zarr"; CK="$D/checkpoints/ink_9um"
cd "$HOME/Projects/villa/vesuvius"
for c in 42:075000 43:050000; do
  o="$R/ink/w035_s${c%%:*}_${c##*:}.tif"; [[ -f "$o" ]] && continue
  start=$SECONDS
  uv run --extra models python -m vesuvius.ink_detection.inference.infer "$Z" \
    "$CK/hybrid_3d2d-seed${c%%:*}/step-${c##*:}.pth" "$o" --overlap 0.5 --blend-mode hann \
    --batch-size 32 --device mps --direction both --no-compile > "${o%.tif}.log" 2>&1 \
    && echo "done $(basename "$o") in $((SECONDS-start))s" || { echo "FAILED:"; tail -5 "${o%.tif}.log"; }
done
uv run --extra models python "$HOME/Projects/vesuvius-mac/scripts/search_report.py" "$R" "$R"
echo "Control report: $R/report.csv"
