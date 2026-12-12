#!/usr/bin/env bash
# Put set-aside patches back through the papyrus-fibre check (for rounds where the check could not run,
# e.g. the Mac slept). Patches that pass move back into the kept set; the next scout round reads them.
# Usage: bash recheck-rejected.sh <scroll> <name-prefix>     e.g. bash recheck-rejected.sh PHerc0257 auto_grown_202612111[23]
# Load: light CPU, a few minutes. Nothing is deleted.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
SCROLL="${1:?usage: recheck-rejected.sh <scroll> <name-prefix>}"; PRE="${2:?give a name prefix}"
REPO="$HOME/Projects/vesuvius-mac"; ROOT="$HOME/Projects/vesuvius-data/scout/$SCROLL"; CTL="$REPO/search/scout/$SCROLL"
SEGS="$ROOT/segments"; VOLS="$ROOT/volumes"; REJ="$ROOT/rejected-segments"; MIN_FIBRE="${MIN_FIBRE:-0.5}"
py() { ( cd "$HOME/Projects/villa/vesuvius" && uv run --extra models --with zarr python "$@" ); }
names="$(ls "$REJ" | grep -E "^$PRE" | grep -v '\.zarr$' || true)"; n=$(echo "$names" | grep -c . || true)
(( n > 0 )) || { echo "no set-aside patches match $PRE"; exit 0; }
have=""; for x in $names; do [[ -d "$REJ/$x.zarr/0" ]] && have="$have $x"; done
echo "== $(date +%H:%M) rechecking $(echo $have | wc -w | tr -d ' ') of $n set-aside patches (the rest have no finished render)"
good="$(py "$REPO/scripts/texture_gate.py" --batch "$REJ" "$CTL" "$MIN_FIBRE" $have)" || { echo "the fibre check failed to run"; exit 1; }
k=0; for x in $good; do mv "$REJ/$x" "$SEGS/" && mv "$REJ/$x.zarr" "$VOLS/$x.zarr" && k=$((k+1)); done
echo "== $(date +%H:%M) $k patches pass and are back in the kept set. Tell Claude: recheck done, $k restored."
