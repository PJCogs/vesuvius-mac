#!/usr/bin/env bash
# Run six public ink_9um checkpoints, both depth directions, on a surface
# volume rendered by VC3D ("Render segment").
#
# Usage:  bash run-ink-on-export.sh <label> [export-uuid]
#   label        short name for the outputs, e.g. pherc0813-seg01
#   export-uuid  folder name under VC3D's exports directory; if omitted, the
#                most recently modified export is used.
#
# Load: light to moderate. 6 short GPU runs (about 1 minute each for a 2 cm
# patch), about 1 GB of memory, lowered priority. Finished outputs are skipped.
set -uo pipefail
label="${1:?give a label, e.g. pherc0813-seg01}"
EXPORTS="$HOME/Library/Application Support/Vesuvius Challenge/VC3D/exports"
if [[ $# -ge 2 ]]; then exp="$EXPORTS/$2"; else exp="$(ls -td "$EXPORTS"/*/ | head -1)"; fi
exp="${exp%/}"
echo "export folder: $exp"
ls -la "$exp"
# The surface volume is the Zarr group inside the export folder.
z="$(find "$exp" -maxdepth 2 \( -name ".zgroup" -o -name "zarr.json" -o -name ".zattrs" \) -print | head -1)"
if [[ -z "$z" ]]; then echo "No Zarr found in $exp - paste this output to Claude."; exit 1; fi
z="$(dirname "$z")"
echo "surface volume: $z ($(du -sh "$z" | cut -f1))"

DATA="$HOME/Projects/vesuvius-data"; CK="$DATA/checkpoints/ink_9um"; OUT="$DATA/exports-ink/$label"
mkdir -p "$OUT"
cd "$HOME/Projects/villa/vesuvius"
for seed in 42 43; do for step in 020000 050000 075000; do
  o="$OUT/${label}_s${seed}_${step}.tif"
  if [[ -f "$o" ]]; then echo "skip $(basename "$o")"; continue; fi
  start=$SECONDS
  nice -n 10 uv run --extra models python -m vesuvius.ink_detection.inference.infer \
    "$z" "$CK/hybrid_3d2d-seed$seed/step-$step.pth" "$o" \
    --overlap 0.5 --blend-mode hann --batch-size 4 --device mps --direction both \
    > "${o%.tif}.log" 2>&1 \
    && echo "done $(basename "$o") in $((SECONDS-start))s" \
    || { echo "FAILED $(basename "$o"):"; tail -5 "${o%.tif}.log"; }
done; done
echo "Outputs in $OUT"
