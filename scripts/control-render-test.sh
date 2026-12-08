#!/usr/bin/env bash
# Pipeline control: take the organizers' SURFACE for w035 (shape only), render
# the scan along it with OUR tool and OUR settings (exactly as the PHerc. 0813
# search does), then run the ink model on our render. w035 has known letters,
# so this shows whether our rendering step feeds the model what it expects.
# Usage: bash control-render-test.sh
# Load: moderate to heavy for roughly 10-15 minutes (rendering uses several CPU
#       cores and downloads scan data; the ink step uses the GPU for ~4 minutes).
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
BIN="$HOME/Projects/villa/volume-cartographer/build-macos/bin"
D="$HOME/Projects/vesuvius-data/control"; mkdir -p "$D"
SEG="s3://vesuvius-challenge-open-data/PHerc0139/segments/20260317000000-w035_2026031718"
MESH="20260317000000-on-20250728140407-9.362um-t2.tifxyz"
VOL="s3://vesuvius-challenge-open-data/PHerc0139/volumes/20250728140407-9.362um-1.2m-113keV-masked.zarr/"
CK="$HOME/Projects/vesuvius-data/checkpoints/ink_9um/hybrid_3d2d-seed42/step-075000.pth"

echo "== $(date +%H:%M) downloading the w035 surface (small)"
aws s3 sync --no-sign-request --only-show-errors "$SEG/mesh/$MESH/" "$D/$MESH/"
ls -la "$D/$MESH" | sed 's/^/   /'; echo "   meta: $(cat "$D/$MESH/meta.json" | tr -d '\n' | cut -c1-400)"

echo "== $(date +%H:%M) rendering with our tool and our settings"
if [[ ! -d "$D/w035_ours.zarr/0" ]]; then
  nice -n 5 "$BIN/vc_render_tifxyz" --volume "$VOL" --segmentation "$D/$MESH" --zarr-output "$D/w035_ours.zarr" \
    --scale 1 --group-idx 0 --num-slices 28 --cache-gb 4 --voxel-size 9.362 --voxel-unit micrometer > "$D/render.log" 2>&1 \
    || { echo "   render FAILED:"; tail -8 "$D/render.log"; echo "Tell Claude: control render failed."; exit 1; }
fi
echo "   rendered: $(du -sh "$D/w035_ours.zarr" | cut -f1)"

echo "== $(date +%H:%M) ink model on our render (both depth directions)"
( cd "$HOME/Projects/villa/vesuvius" && uv run --extra models python -m vesuvius.ink_detection.inference.infer \
    "$D/w035_ours.zarr" "$CK" "$D/w035_ours_pred.tif" \
    --overlap 0.5 --blend-mode hann --batch-size 8 --device mps --direction both ) > "$D/infer.log" 2>&1 \
  && echo "   predictions written" || { echo "   inference FAILED:"; tail -8 "$D/infer.log"; }
ls "$D" | sed 's/^/   /'
echo "== $(date +%H:%M) done. Tell Claude: control done."
