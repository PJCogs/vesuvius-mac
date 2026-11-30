#!/usr/bin/env bash
# One-off: collect what the overnight search needs to know about this Mac and
# about how VC3D set up PHerc. 0813. Read-only apart from writing one notes file.
# Load: light.
set -uo pipefail
OUT="$HOME/Projects/vesuvius-mac/notes/search-diagnose.txt"
A="$HOME/Library/Application Support/Vesuvius Challenge/VC3D"
BIN="$HOME/Projects/villa/volume-cartographer/build-macos/bin"
{
  echo "== machine"; sysctl -n hw.ncpu hw.perflevel0.physicalcpu hw.perflevel1.physicalcpu hw.memsize 2>&1
  echo "== project file"; cat "$A/projects/open_data/PHerc0813.vcproj" 2>&1
  echo; echo "== projects dir"; ls -la "$A/projects" "$A/projects/open_data" 2>&1
  echo "== remote cache (top)"; ls "$HOME/.VC3D/remote_cache" 2>&1 | head -30; du -sh "$HOME/.VC3D/remote_cache" 2>&1
  echo "== normal grids anywhere"; find "$A" "$HOME/.VC3D" -maxdepth 6 -iname "*normal*" 2>/dev/null | head -20
  echo "== grow tool help"; "$BIN/vc_grow_seg_from_seed" --help 2>&1 | head -60
  echo "== predictions on server"
  aws s3 ls --no-sign-request s3://vesuvius-challenge-open-data/PHerc0813/representations/predictions/ 2>&1
  for d in $(aws s3 ls --no-sign-request s3://vesuvius-challenge-open-data/PHerc0813/representations/predictions/ | awk '$1=="PRE"{print $2}'); do
    echo "-- $d"; aws s3 ls --no-sign-request "s3://vesuvius-challenge-open-data/PHerc0813/representations/predictions/$d" 2>&1 | head -20
  done
} > "$OUT" 2>&1
echo "Saved to $OUT ($(wc -l < "$OUT") lines)"
