cd ~/Downloads/"OpenWolf 2"
cat > README.md <<'EOF'
# OpenWolf

**Your Mac. Your Workspace. Your Freedom.**

Free, native macOS utilities written in Swift. No subscriptions, ads or accounts.

**Status:** early preview (0.5). Each app covers basic features only.

## Apps
- **Control Center:** open and manage the apps
- **Clipboard:** text history with search and pins
- **Tiles:** window snapping
- **Widgets:** desktop clock and system figures
- **MenuBar:** CPU, memory, disk and battery
- **Wallpaper:** wallpaper rotation
- **Dock:** a second Dock for favorite and running apps
- **Island:** music controls and timer
- **Trackpad:** swipe shortcuts
- **Files:** two-panel file manager
- **Unlock:** private note behind Touch ID or password

## Build
Needs macOS 14 or later and Xcode 16 or later.

    swift test
    ./Scripts/make-app.sh

The apps appear in `build/`. They are not notarized.

## Privacy
No data collection. Clipboard history is stored unencrypted on your Mac.

OpenWolf is not affiliated with ZincWolf or Apple.
EOF
