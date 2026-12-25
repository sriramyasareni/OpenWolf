public struct WolfApp: Identifiable, Hashable, Sendable {
  public let id, name, symbol, summary, limit: String
  public let phase: Int
  public var bundleID: String { "org.openwolf.\(id)" }

  public static let all: [WolfApp] = [
    .init("clipboard", "Clipboard", "doc.on.clipboard", "Searchable local copy history", "macOS has no copy notification, so it must check periodically.", 2),
    .init("tiles", "Tiles", "rectangle.split.2x1", "Snap and arrange windows", "Needs Accessibility permission; cannot be sandboxed.", 2),
    .init("widgets", "Widgets", "square.grid.2x2", "Desktop widgets", "WeatherKit needs a paid developer account; use another weather source.", 2),
    .init("menubar", "MenuBar", "menubar.rectangle", "System figures in the menu bar", "Some sensors have no public API.", 2),
    .init("island", "Island", "capsule.tophalf.filled", "Live panel around the notch", "Cannot read other apps' notifications.", 3),
    .init("dock", "Dock", "dock.rectangle", "A customisable second Dock", "Apple's Dock cannot be restyled; this is a separate panel.", 3),
    .init("wallpaper", "Wallpaper", "photo.on.rectangle", "Wallpapers per display", "The public API sets the current Space only.", 3),
    .init("trackpad", "Trackpad", "hand.draw", "Gesture shortcuts", "System-wide raw touches have no public API.", 3),
    .init("files", "Files", "folder", "Two-panel file manager", "Protected folders need the user's permission.", 4),
    .init("unlock", "Unlock", "touchid", "Touch ID companion", "Cannot replace or bypass the macOS lock screen.", 4)
  ]

  init(_ id: String, _ name: String, _ symbol: String, _ summary: String, _ limit: String, _ phase: Int) {
    self.id = id; self.name = name; self.symbol = symbol
    self.summary = summary; self.limit = limit; self.phase = phase
  }

  public static func search(_ query: String) -> [WolfApp] {
    let q = query.lowercased()
    return q.isEmpty ? all : all.filter { "\($0.name) \($0.summary)".lowercased().contains(q) }
  }
}
