#!/usr/bin/env bash
# Download the organizers' own published ink predictions for the six PHerc. 0800
# segments (18 small TIFF files, about 22 MB in total). Load: light.
set -uo pipefail
B="s3://vesuvius-challenge-open-data/PHerc0800/segments"
DEST="$HOME/Projects/vesuvius-data/pherc0800/team-ink"
mkdir -p "$DEST"
for seg in $(aws s3 ls --no-sign-request "$B/" | awk '{print $2}'); do
  aws s3 cp --no-sign-request --recursive --exclude "*" --include "*.tif" --exclude "downsampled/*" \
    "$B/${seg}ink-detection/" "$DEST/" --only-show-errors
  echo "fetched ${seg%/}"
done
ls -lh "$DEST" | awk '{print $5, $9}'
echo "Saved to $DEST"
