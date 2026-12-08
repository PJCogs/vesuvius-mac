#!/usr/bin/env bash
# Install (or update) the nightly search job for this user. It starts the
# version 2 search (search-expand.sh: grow from confirmed patches, texture gate)
# every day at 22:15 unless ~/Projects/vesuvius-mac/search/SUSPEND
# exists. Remove it with uninstall-nightly.sh. Nothing here needs sudo.
set -euo pipefail
LABEL="com.cognexsys.vesuvius-search"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
PATCHES="${1:-5000}"; HOURS="${2:-9.5}"; GROW="${3:-12}"; INKW="${4:-4}"
mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Projects/vesuvius-mac/search"
cat > "$PLIST" <<XML
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array>
    <string>/bin/bash</string>
    <string>$HOME/Projects/vesuvius-mac/scripts/search-expand.sh</string>
    <string>$PATCHES</string><string>$HOURS</string><string>$GROW</string><string>$INKW</string>
  </array>
  <key>StartCalendarInterval</key><dict><key>Hour</key><integer>22</integer><key>Minute</key><integer>15</integer></dict>
  <key>StandardOutPath</key><string>$HOME/Projects/vesuvius-mac/search/nightly.out</string>
  <key>StandardErrorPath</key><string>$HOME/Projects/vesuvius-mac/search/nightly.out</string>
  <key>ProcessType</key><string>Background</string>
</dict></plist>
XML
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"
echo "Installed: version 2 search runs daily at 22:15 for up to $HOURS hours ($GROW grow workers, $INKW ink workers)."
echo "Suspend:   touch ~/Projects/vesuvius-mac/search/SUSPEND"
echo "Resume:    rm ~/Projects/vesuvius-mac/search/SUSPEND"
echo "Remove:    bash ~/Projects/vesuvius-mac/scripts/uninstall-nightly.sh"
