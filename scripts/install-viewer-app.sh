#!/usr/bin/env bash
# Install "Scroll Patch Viewer" as a Mac app that opens the patch viewer page.
# The icon is the VC3D cube with its colours rotated (blue-green instead of
# orange-pink) so the two apps are easy to tell apart.
# Usage: bash install-viewer-app.sh        Remove: drag the app to the Trash.
# Load: light, a few seconds.
set -euo pipefail
REPO="$HOME/Projects/vesuvius-mac"; APP="/Applications/Scroll Patch Viewer.app"
PAGE="$HOME/Projects/vesuvius-data/viewer/index.html"
[[ -f "$PAGE" ]] || { echo "Viewer page not found at $PAGE"; exit 1; }
rm -rf "$APP"; mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
iconutil -c icns "$REPO/viewer/icon/viewer.iconset" -o "$APP/Contents/Resources/viewer.icns"
cat > "$APP/Contents/MacOS/viewer" <<'LAUNCH'
#!/bin/bash
PAGE="$HOME/Projects/vesuvius-data/viewer/index.html"
if [[ -f "$PAGE" ]]; then open "$PAGE"
else osascript -e 'display alert "Scroll Patch Viewer" message "The viewer page was not found in Projects/vesuvius-data/viewer. Ask Claude to rebuild it."'; fi
LAUNCH
chmod +x "$APP/Contents/MacOS/viewer"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Scroll Patch Viewer</string>
  <key>CFBundleDisplayName</key><string>Scroll Patch Viewer</string>
  <key>CFBundleIdentifier</key><string>com.cognexsys.scroll-patch-viewer</string>
  <key>CFBundleExecutable</key><string>viewer</string>
  <key>CFBundleIconFile</key><string>viewer</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSUIElement</key><true/>
</dict></plist>
PLIST
touch "$APP"
# Make the Dock and Finder pick up the new icon (the Dock blinks for a second).
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP" 2>/dev/null || true
killall Dock 2>/dev/null || true
echo "Installed: $APP"
echo "Open it from Applications, Launchpad or Spotlight (type: Scroll Patch Viewer)."
