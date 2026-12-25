# Phase 3
Files: Shared/Core/Media.swift (Music control, swipe detection), one App.swift each in
Applications/OpenWolfWallpaper, Dock, Island and Trackpad, and Tests/CoreTests/SwipeTests.swift.
Package.swift and Scripts/make-app.sh now include the four apps.

Limitations
- Wallpaper: no favourites, collections, search or video. Affects the current Space. Re-choose protected folders if macOS denies access.
- Dock: main display only; no drag and drop, auto-hide, widgets or profiles. Apple's Dock is unchanged.
- Island: Apple Music only; no notifications, file progress, notes or clipboard.
- Trackpad: modifier plus two-finger swipe only. The front app also scrolls.
