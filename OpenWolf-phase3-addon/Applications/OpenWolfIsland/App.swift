import SwiftUI
import AppKit
import OpenWolfCore

struct IslandView: View {
  @State private var open = false
  @State private var end: Date?
  @State private var alarm: Task<Void, Never>?
  @State private var stats = SystemStats()

  var body: some View {
    VStack(spacing: 10) {
      Button { open.toggle() } label: {
        HStack {
          Image(systemName: "pawprint.fill")
          if let end, end > .now { Text(timerInterval: Date.now...end, countsDown: true) }
          else if let battery = stats.battery { Text("\(battery)%") }
        }.frame(minWidth: 120)
      }.buttonStyle(.plain)
      if open {
        HStack(spacing: 20) {
          Button("Previous", systemImage: "backward.fill") { Music.send("previous track") }
          Button("Play or pause", systemImage: "playpause.fill") { Music.send("playpause") }
          Button("Next", systemImage: "forward.fill") { Music.send("next track") }
        }.labelStyle(.iconOnly)
        HStack {
          Button("5 min") { start(5) }
          Button("25 min") { start(25) }
          Button("Stop") { alarm?.cancel(); end = nil }
          Button("Quit") { NSApp.terminate(nil) }
        }
      }
    }
    .padding(10)
    .background(.black, in: RoundedRectangle(cornerRadius: 18))
    .environment(\.colorScheme, .dark)
    .animation(.spring, value: open)
    .frame(width: 360, height: 140, alignment: .top)
  }
  private func start(_ minutes: Int) {
    alarm?.cancel()
    end = .now.addingTimeInterval(Double(minutes) * 60)
    alarm = Task {
      try? await Task.sleep(for: .seconds(minutes * 60))
      if !Task.isCancelled { NSSound.beep(); end = nil }
    }
  }
}

final class Delegate: NSObject, NSApplicationDelegate {
  var panel: NSPanel?
  func applicationDidFinishLaunching(_ notification: Notification) {
    NSApp.setActivationPolicy(.accessory)
    guard let screen = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) ?? NSScreen.main else { return }
    let panel = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    panel.contentView = NSHostingView(rootView: IslandView())
    panel.backgroundColor = .clear
    panel.level = .statusBar
    panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
    let top = screen.frame.maxY - screen.safeAreaInsets.top
    panel.setFrame(NSRect(x: screen.frame.midX - 180, y: top - 140, width: 360, height: 140), display: true)
    panel.orderFrontRegardless()
    self.panel = panel
  }
}

@main struct IslandApp: App {
  @NSApplicationDelegateAdaptor(Delegate.self) private var delegate
  var body: some Scene { Settings { EmptyView() } }
}
