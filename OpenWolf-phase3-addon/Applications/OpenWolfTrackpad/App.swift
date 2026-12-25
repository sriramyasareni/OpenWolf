import SwiftUI
import AppKit
import OpenWolfCore

enum Action: String, CaseIterable {
  case none = "Nothing", play = "Play or pause", next = "Next track", previous = "Previous track", finder = "Open Finder"
  @MainActor func run() {
    switch self {
    case .none: break
    case .play: Music.send("playpause")
    case .next: Music.send("next track")
    case .previous: Music.send("previous track")
    case .finder: NSWorkspace.shared.open(URL(filePath: "/System/Library/CoreServices/Finder.app"))
    }
  }
}

final class Delegate: NSObject, NSApplicationDelegate {
  private var x = 0.0
  private var y = 0.0
  private var fired = false

  func applicationDidFinishLaunching(_ notification: Notification) {
    NSApp.setActivationPolicy(.accessory)
    UserDefaults.standard.register(defaults: ["left": Action.previous.rawValue, "right": Action.next.rawValue,
                                              "up": Action.play.rawValue, "down": Action.finder.rawValue])
    NSEvent.addGlobalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
      let held = event.modifierFlags.intersection([.control, .option, .command, .shift]) == [.control, .option]
      let began = event.phase.contains(.began)
      let sign = event.isDirectionInvertedFromDevice ? 1.0 : -1.0
      let dx = Double(event.scrollingDeltaX) * sign, dy = Double(event.scrollingDeltaY) * sign
      let touching = !event.phase.isEmpty
      MainActor.assumeIsolated {
        guard let self else { return }
        if began { self.x = 0; self.y = 0; self.fired = false }
        guard held, touching, !self.fired else { return }
        self.x += dx; self.y += dy
        guard let swipe = Swipe.detect(x: self.x, y: self.y) else { return }
        self.fired = true
        Action(rawValue: UserDefaults.standard.string(forKey: swipe.rawValue) ?? "")?.run()
      }
    }
  }
}

struct Choice: View {
  let swipe: Swipe
  @AppStorage private var action: String
  init(swipe: Swipe) {
    self.swipe = swipe
    _action = AppStorage(wrappedValue: Action.none.rawValue, swipe.rawValue)
  }
  var body: some View {
    Picker("Swipe \(swipe.rawValue)", selection: $action) {
      ForEach(Action.allCases, id: \.rawValue) { Text($0.rawValue).tag($0.rawValue) }
    }
  }
}

@main struct TrackpadApp: App {
  @NSApplicationDelegateAdaptor(Delegate.self) private var delegate
  var body: some Scene {
    MenuBarExtra("Trackpad", systemImage: "hand.draw") {
      Text("Hold Control+Option and swipe with two fingers")
      ForEach(Swipe.allCases, id: \.self) { Choice(swipe: $0) }
      Button("Quit") { NSApp.terminate(nil) }
    }
  }
}
