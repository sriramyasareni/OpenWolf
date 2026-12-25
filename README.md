# OpenWolf 0.2 (Phases 1 and 2, not yet compiled)

## Build, test, install (Xcode 16 or later)
    swift test
    ./Scripts/make-app.sh
Drag the apps from build/ to Applications. To try one without installing: swift run Clipboard

## Files
- Shared/Core: Catalog (app list), Logic (clip history, tile frames), SystemStats (CPU, memory, disk, battery)
- Shared/DesignSystem: themes and card style
- Applications/OpenWolf*: one app per folder, entry point in App.swift
- Tests/CoreTests: catalog, history and tiling tests

## Demonstration
- Clipboard: copy two things, open its menu bar icon, search, pin.
- Tiles: allow Accessibility, focus a window, press Control+Option+Left.
- Widgets: drag the panel on the desktop.
- MenuBar: switch Compact on.

## Known limitations
- Clipboard: text only (no images or files), no categories, expiry or shortcut. History is stored unencrypted.
- Tiles: no drag-to-snap, custom zones or saved workspaces. Shortcuts also reach the front app.
- Widgets: clock, date and system figures only; no weather, calendar, music or resizing.
- MenuBar: no network speed, Git status or dev servers.
- No UI or permission tests. Ad-hoc signed rebuilds may need Accessibility granted again.
