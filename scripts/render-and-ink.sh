#!/usr/bin/env bash
# Render a VC3D segment to a Zarr surface volume with the source-built
# vc_render_tifxyz, then run six public ink_9um checkpoints on it in both
# depth directions. (VC3D's own "Render segment" wrote TIFF slices, which the
# ink tool cannot read.)
#
# Usage: bash render-and-ink.sh <surface-uuid> <label> [scroll] [volume]
# The surface is read from VC3D's project store (<scroll>.vcobj) by its UUID
# (right-click the segment in VC3D > Copy UUID).
# Load: light to moderate. One render (seconds to a minute, streams scan
# chunks into VC3D's shared cache, 4 GB memory cap), then 6 GPU runs of about
# a minute each at lowered priority. Finished outputs are skipped.
set -uo pipefail
seg="${1:?surface UUID, e.g. bde25956-c754-46d6-b524-8c9b9e928028}"
label="${2:?label, e.g. pherc0813-seg01}"
scroll="${3:-PHerc0813}"
volume="${4:-20250821151723-9.362um-1.2m-113keV-masked.zarr}"
BIN="$HOME/Projects/villa/volume-cartographer/build-macos/bin"
DATA="$HOME/Projects/vesuvius-data"; CK="$DATA/checkpoints/ink_9um"
Z="$DATA/segments/$label/${label}_surface.zarr"; OUT="$DATA/segments/$label/ink"
mkdir -p "$OUT"

STORE="$HOME/Library/Application Support/Vesuvius Challenge/VC3D/projects/open_data/$scroll.vcobj"
echo "== store: $STORE"
if [[ ! -e "$STORE" ]]; then echo "Store not found. Paste this to Claude."; exit 1; fi

echo "== rendering surface $seg to $Z"
if [[ -d "$Z" ]]; then echo "already rendered, skipping"; else
  "$BIN/vc_render_tifxyz" \
    --volume "s3://vesuvius-challenge-open-data/$scroll/volumes/$volume/" \
    --store "$STORE" --surface "$seg" --zarr-output "$Z" \
    --scale 1 --group-idx 0 --num-slices 28 --cache-gb 4 \
    --voxel-size 9.362 --voxel-unit micrometer 2>&1 | tail -20
fi
if [[ ! -d "$Z" ]]; then echo "Render produced no Zarr. Paste the lines above to Claude."; exit 1; fi
echo "surface volume: $(du -sh "$Z" | cut -f1)"

echo "== inference"
cd "$HOME/Projects/villa/vesuvius"
for seed in 42 43; do for step in 020000 050000 075000; do
  o="$OUT/${label}_s${seed}_${step}.tif"
  if [[ -f "$o" ]]; then echo "skip $(basename "$o")"; continue; fi
  start=$SECONDS
  nice -n 10 uv run --extra models python -m vesuvius.ink_detection.inference.infer \
    "$Z" "$CK/hybrid_3d2d-seed$seed/step-$step.pth" "$o" \
    --overlap 0.5 --blend-mode hann --batch-size 4 --device mps --direction both \
    > "${o%.tif}.log" 2>&1 \
    && echo "done $(basename "$o") in $((SECONDS-start))s" \
    || { echo "FAILED $(basename "$o"):"; tail -5 "${o%.tif}.log"; }
done; done
echo "Outputs in $OUT"
