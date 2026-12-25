import SwiftUI
import AppKit
import OpenWolfCore
import DesignSystem

struct Board: View {
  @State private var stats = SystemStats()
  var body: some View {
    VStack(spacing: 8) {
      TimelineView(.everyMinute) { context in
        VStack(alignment: .leading) {
          Text(context.date, format: .dateTime.hour().minute()).font(.system(size: 44, weight: .semibold, design: .rounded))
          Text(context.date, format: .dateTime.weekday(.wide).day().month(.wide))
        }.glassCard()
      }
      VStack(alignment: .leading) {
        Text("CPU \(stats.cpu)%, memory \(stats.memory)%")
        Text("\(stats.diskFreeGB) GB free")
        if let battery = stats.battery { Text("Battery \(battery)%") }
      }.glassCard()
    }.frame(width: 240)
  }
}

final class Delegate: NSObject, NSApplicationDelegate {
  var panel: NSPanel?
  func applicationDidFinishLaunching(_ notification: Notification) {
    NSApp.setActivationPolicy(.accessory)
    let panel = NSPanel(contentRect: NSRect(x: 60, y: 400, width: 240, height: 200),
                        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    panel.contentView = NSHostingView(rootView: Board())
    panel.backgroundColor = .clear
    panel.isMovableByWindowBackground = true
    panel.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
    panel.collectionBehavior = [.canJoinAllSpaces, .stationary]
    panel.setFrameAutosaveName("OpenWolfWidgets")
    panel.orderFrontRegardless()
    self.panel = panel
  }
}

@main struct WidgetsApp: App {
  @NSApplicationDelegateAdaptor(Delegate.self) private var delegate
  var body: some Scene {
    MenuBarExtra("Widgets", systemImage: "square.grid.2x2") {
      Button("Show or hide widgets") {
        if let p = delegate.panel { p.isVisible ? p.orderOut(nil) : p.orderFrontRegardless() }
      }
      Button("Quit") { NSApp.terminate(nil) }
    }
  }
}
