#!/usr/bin/env bash
# Lesson 1: see what a training example is. Downloads the published ink labels
# for segment w035 (labels only, small) and draws them over the scan data you
# already have. Load: light.
set -uo pipefail
export PATH="/opt/homebrew/bin:$HOME/.local/bin:/usr/bin:/bin:$PATH"
D="$HOME/Projects/vesuvius-data"; L="$D/train/ink_9um/labels/native9-scrollprizeorg-21slices/w035"
mkdir -p "$L"
uvx --from huggingface_hub hf buckets sync \
  hf://buckets/scrollprize/datasets/ink_9um/labels/native9-scrollprizeorg-21slices/w035 "$L" 2>&1 | tail -3
# The trainer expects the scan data next to the labels under this name.
[[ -e "$L/surface-volume.zarr" ]] || ln -s "$D/ink-dataset/pherc0139/w035/w035_9um.zarr" "$L/surface-volume.zarr"
ls -la "$L"; du -sh "$L"/*.zarr 2>/dev/null
cd "$HOME/Projects/villa/vesuvius"
uv run --extra models python "$HOME/Projects/vesuvius-mac/lessons/lesson1_overlay.py" "$L" "$HOME/Projects/vesuvius-mac/lessons/lesson1-w035.jpg"
