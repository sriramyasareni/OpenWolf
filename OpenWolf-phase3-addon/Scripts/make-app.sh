#!/bin/sh
# Builds ad-hoc signed apps for your own Mac. They are NOT notarized.
set -eu
cd "$(dirname "$0")/.."
swift build -c release
BIN="$(swift build -c release --show-bin-path)"
for NAME in ControlCenter Clipboard Tiles Widgets MenuBar Wallpaper Dock Island Trackpad; do
  ID=$(echo "$NAME" | tr '[:upper:]' '[:lower:]')
  APP="build/OpenWolf $NAME.app"
  AGENT="<true/>"; [ "$NAME" = ControlCenter ] && AGENT="<false/>"
  mkdir -p "$APP/Contents/MacOS"
  cp "$BIN/$NAME" "$APP/Contents/MacOS/"
  cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>org.openwolf.$ID</string>
<key>CFBundleName</key><string>OpenWolf $NAME</string>
<key>CFBundleExecutable</key><string>$NAME</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key>$AGENT
<key>NSAppleEventsUsageDescription</key><string>Controls playback in Music when you ask.</string>
</dict></plist>
PLIST
  codesign --force --sign - "$APP"
done
echo "Apps are in build/. Drag them to Applications."
