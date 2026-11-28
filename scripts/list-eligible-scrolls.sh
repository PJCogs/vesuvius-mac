#!/usr/bin/env bash
# List what is published on the open-data server for each scroll eligible for a
# First Letters prize (list from scrollprize.org/src/data/prizeEligibility.json,
# villa commit a7d4f8849). Read-only; downloads nothing but directory listings.
set -uo pipefail
OUT="$HOME/Projects/vesuvius-mac/notes/eligible-scrolls-s3.txt"
B="s3://vesuvius-challenge-open-data"
: > "$OUT"
for s in PHerc0125 PHerc0175A PHerc0175B PHerc0191 PHerc0257 PHerc0268 PHerc0358 \
         PHerc0483A PHerc0483B PHerc0490A PHerc0490B PHerc0800 PHerc0813 PHerc0826 \
         PHerc1203 PHerc1218 PHerc1545; do
  {
    echo "=================== $s"
    echo "--- top level"
    aws s3 ls --no-sign-request "$B/$s/" 2>&1
    for sub in volumes segments representations predictions; do
      echo "--- $sub/ (first 40)"
      aws s3 ls --no-sign-request "$B/$s/$sub/" 2>&1 | head -40
    done
    echo "--- number of entries in segments/"
    aws s3 ls --no-sign-request "$B/$s/segments/" 2>/dev/null | wc -l
  } >> "$OUT"
  echo "listed $s"
done
echo "Saved to $OUT"
