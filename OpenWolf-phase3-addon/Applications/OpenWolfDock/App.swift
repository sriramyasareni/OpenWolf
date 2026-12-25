import SwiftUI
import AppKit
import Combine
import DesignSystem

struct DockView: View {
  @State private var pinned = UserDefaults.standard.stringArray(forKey: "pinned")
    ?? ["/System/Library/CoreServices/Finder.app", "/System/Applications/Utilities/Terminal.app"]
  @State private var running: Set<String> = []
  @State private var hovered: String?
  private let changes = NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.didLaunchApplicationNotification)
    .merge(with: NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.didTerminateApplicationNotification))

  var body: some View {
    HStack(alignment: .bottom, spacing: 8) {
      ForEach(pinned, id: \.self) { path in
        Button { NSWorkspace.shared.open(URL(filePath: path)) } label: {
          VStack(spacing: 2) {
            Image(nsImage: NSWorkspace.shared.icon(forFile: path)).resizable()
              .frame(width: hovered == path ? 60 : 44, height: hovered == path ? 60 : 44)
            Circle().fill(running.contains(path) ? Wolf.amber : .clear).frame(width: 5, height: 5)
          }
        }
        .buttonStyle(.plain)
        .onHover { hovered = $0 ? path : nil }
        .contextMenu { Button("Remove") { save(pinned.filter { $0 != path }) } }
      }
      Button("Add app", systemImage: "plus") { add() }.labelStyle(.iconOnly)
      Button("Quit Dock", systemImage: "xmark") { NSApp.terminate(nil) }.labelStyle(.iconOnly)
    }
    .padding(10)
    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
    .animation(.snappy, value: hovered)
    .frame(width: 800, height: 100, alignment: .bottom)
    .onAppear { refresh() }
    .onReceive(changes) { _ in refresh() }
  }
  private func refresh() { running = Set(NSWorkspace.shared.runningApplications.compactMap { $0.bundleURL?.path }) }
  private func save(_ list: [String]) { pinned = list; UserDefaults.standard.set(list, forKey: "pinned") }
  private func add() {
    NSApp.activate()
    let panel = NSOpenPanel()
    panel.directoryURL = URL(filePath: "/Applications")
    panel.allowedContentTypes = [.application]
    if panel.runModal() == .OK, let path = panel.url?.path, !pinned.contains(path) { save(pinned + [path]) }
  }
}

final class Delegate: NSObject, NSApplicationDelegate {
  var panel: NSPanel?
  func applicationDidFinishLaunching(_ notification: Notification) {
    NSApp.setActivationPolicy(.accessory)
    let area = NSScreen.main?.visibleFrame ?? .zero
    let panel = NSPanel(contentRect: NSRect(x: area.midX - 400, y: area.minY + 4, width: 800, height: 100),
                        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    panel.contentView = NSHostingView(rootView: DockView())
    panel.backgroundColor = .clear
    panel.level = .floating
    panel.collectionBehavior = [.canJoinAllSpaces]
    panel.orderFrontRegardless()
    self.panel = panel
  }
}

@main struct DockApp: App {
  @NSApplicationDelegateAdaptor(Delegate.self) private var delegate
  var body: some Scene { Settings { EmptyView() } }
}
