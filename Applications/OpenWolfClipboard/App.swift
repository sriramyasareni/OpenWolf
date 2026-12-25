import SwiftUI
import AppKit
import OpenWolfCore

@MainActor @Observable final class Store {
  var history = ClipHistory() { didSet { save() } }
  var paused = false
  private var seen = NSPasteboard.general.changeCount
  private let file = URL.applicationSupportDirectory.appending(path: "OpenWolf/clips.json")

  init() {
    if let data = try? Data(contentsOf: file), let saved = try? JSONDecoder().decode(ClipHistory.self, from: data) {
      history = saved
    }
    Task { [weak self] in
      while let self { self.check(); try? await Task.sleep(for: .milliseconds(600)) }
    }
  }
  private func check() {
    let board = NSPasteboard.general
    guard board.changeCount != seen else { return }
    seen = board.changeCount
    let secret = ["org.nspasteboard.ConcealedType", "org.nspasteboard.TransientType"]
    if paused || board.types?.contains(where: { secret.contains($0.rawValue) }) == true { return }
    if let text = board.string(forType: .string), text.utf8.count < 100_000 { history.add(text) }
  }
  func copy(_ text: String) {
    NSPasteboard.general.clearContents()
    NSPasteboard.general.setString(text, forType: .string)
  }
  private func save() {
    let folder = file.deletingLastPathComponent()
    try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
    try? JSONEncoder().encode(history).write(to: file, options: .atomic)
  }
}

struct ClipList: View {
  @Bindable var store: Store
  @State private var query = ""
  var body: some View {
    let found = store.history.clips.filter { query.isEmpty || $0.text.localizedCaseInsensitiveContains(query) }
    VStack {
      TextField("Search clips", text: $query)
      List(found.filter(\.pinned) + found.filter { !$0.pinned }) { clip in
        HStack {
          Button { store.copy(clip.text) } label: {
            Text(clip.text).lineLimit(2).frame(maxWidth: .infinity, alignment: .leading)
          }
          Button("Pin", systemImage: clip.pinned ? "pin.fill" : "pin") { store.history.togglePin(clip.id) }
          Button("Delete", systemImage: "trash") { store.history.remove(clip.id) }
        }.buttonStyle(.borderless).labelStyle(.iconOnly)
      }
      HStack {
        Toggle("Pause", isOn: $store.paused)
        Spacer()
        Button("Clear all") { store.history.clear() }
        Button("Quit") { NSApp.terminate(nil) }
      }
    }.padding(10).frame(width: 360, height: 420)
  }
}

@main struct ClipboardApp: App {
  @State private var store = Store()
  init() { NSApplication.shared.setActivationPolicy(.accessory) }
  var body: some Scene {
    MenuBarExtra("Clipboard", systemImage: "doc.on.clipboard") { ClipList(store: store) }
      .menuBarExtraStyle(.window)
  }
}
