#!/usr/bin/env bash
# List what is inside the published segments of PHerc. 0800 (and the raw segment
# folder of PHerc. 1203). Read-only; downloads directory listings only.
set -uo pipefail
OUT="$HOME/Projects/vesuvius-mac/notes/pherc0800-segments-s3.txt"
B="s3://vesuvius-challenge-open-data"
: > "$OUT"
for seg in $(aws s3 ls --no-sign-request "$B/PHerc0800/segments/" | awk '{print $2}'); do
  {
    echo "=================== PHerc0800/segments/$seg"
    aws s3 ls --no-sign-request "$B/PHerc0800/segments/$seg" 2>&1
    for sub in $(aws s3 ls --no-sign-request "$B/PHerc0800/segments/$seg" | awk '$1=="PRE"{print $2}'); do
      echo "--- $sub"
      aws s3 ls --no-sign-request "$B/PHerc0800/segments/$seg$sub" 2>&1 | head -30
    done
  } >> "$OUT"
  echo "listed $seg"
done
{
  echo "=================== PHerc1203/segments/raw/ (first 40)"
  aws s3 ls --no-sign-request "$B/PHerc1203/segments/raw/" 2>&1 | head -40
  echo "=================== PHerc0800/representations/predictions/"
  aws s3 ls --no-sign-request "$B/PHerc0800/representations/predictions/" 2>&1 | head -40
} >> "$OUT"
echo "Saved to $OUT"
