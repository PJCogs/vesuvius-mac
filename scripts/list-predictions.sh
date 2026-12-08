#!/usr/bin/env bash
# List, for every eligible scroll, which surface predictions and segments are published.
# Read-only listing of the public bucket; downloads nothing but a short text listing.
# Usage: bash list-predictions.sh      Load: none to speak of. Duration: about a minute.
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
N="$HOME/Projects/vesuvius-mac/notes"; O="$N/predictions-s3-$(date +%Y%m%d).txt"; B="s3://vesuvius-challenge-open-data"
: > "$O"
for s in $(grep "^=====" "$N/eligible-scrolls-s3.txt" | tr -d '= '); do
  { echo "=================== $s"
    echo "--- representations/predictions/"; aws s3 ls --no-sign-request "$B/$s/representations/predictions/" 2>&1 | head -40
    echo "--- representations/predictions/surfaces/"; aws s3 ls --no-sign-request "$B/$s/representations/predictions/surfaces/" 2>&1 | head -40
    echo "--- volumes/"; aws s3 ls --no-sign-request "$B/$s/volumes/" 2>&1 | head -10
    echo "--- segments: $(aws s3 ls --no-sign-request "$B/$s/segments/" 2>/dev/null | wc -l | tr -d ' ')"; } >> "$O"
  echo "listed $s"
done
echo "Saved to $O. Tell Claude: listing done."
