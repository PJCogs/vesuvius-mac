#!/usr/bin/env bash
# Overnight scouting of one scroll: repeats scout.sh expansion rounds (no new random patches)
# until the time limit, so the patches spread outward round by round.
# Usage: bash scout-night.sh <scroll> [hours] [patches-per-round] [workers]
#   e.g. bash scout-night.sh PHerc0125 9          defaults: 9 hours, 48 per round, 12 workers
# Load: 12 CPU cores during growing/rendering, GPU during ink. Overnight-level load.
# Stop: Ctrl+C, or touch ~/Projects/vesuvius-mac/search/SUSPEND (stops before the next round).
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
SCROLL="${1:?usage: scout-night.sh <scroll> [hours] [per-round] [workers]}"; HOURS="${2:-9}"; N="${3:-48}"; W="${4:-12}"
C="$HOME/Projects/vesuvius-mac/search"; END=$(( $(date +%s) + HOURS*3600 )); r=0
if [[ -e "$C/RUNNING.pid" ]] && kill -0 "$(cat "$C/RUNNING.pid")" 2>/dev/null; then echo "Another search is running (pid $(cat "$C/RUNNING.pid")). Not starting."; exit 0; fi
echo $$ > "$C/RUNNING.pid"; trap 'rm -f "$C/RUNNING.pid"' EXIT   # also keeps the 10:15 pm PHerc. 0813 search from starting on top of this
command -v caffeinate >/dev/null && caffeinate -i -w $$ &
echo "===== $(date +%H:%M) night scout of $SCROLL: up to $HOURS h, $N patches per round, $W workers"
while (( $(date +%s) < END - 2400 )); do
  [[ -e "$C/SUSPEND" ]] && { echo "SUSPEND file found - stopping."; break; }
  r=$((r+1)); echo "===== $(date +%H:%M) round $r"
  bash "$HOME/Projects/vesuvius-mac/scripts/scout.sh" "$SCROLL" 0 "$N" "$W" || { echo "round $r ended with an error - stopping."; break; }
done
echo "===== $(date +%H:%M) night scout of $SCROLL finished after $r rounds. Tell Claude: night scout done."
