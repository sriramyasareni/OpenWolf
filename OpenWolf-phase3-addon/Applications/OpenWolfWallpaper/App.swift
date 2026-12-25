import SwiftUI
import AppKit
import UniformTypeIdentifiers

@MainActor @Observable final class Library {
  var images: [URL] = []
  var minutes = 0 { didSet { schedule() } }
  var message = ""
  private var timer: Task<Void, Never>?

  init() {
    if let path = UserDefaults.standard.string(forKey: "folder") { load(URL(filePath: path)) }
  }
  func load(_ folder: URL) {
    let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
    images = files.filter { UTType(filenameExtension: $0.pathExtension)?.conforms(to: .image) == true }
      .sorted { $0.lastPathComponent < $1.lastPathComponent }
    UserDefaults.standard.set(folder.path, forKey: "folder")
  }
  func choose() {
    NSApp.activate()
    let panel = NSOpenPanel()
    panel.canChooseDirectories = true
    panel.canChooseFiles = false
    if panel.runModal() == .OK, let url = panel.url { load(url) }
  }
  func set(_ url: URL, on screens: [NSScreen]) {
    do {
      for screen in screens { try NSWorkspace.shared.setDesktopImageURL(url, for: screen, options: [:]) }
      message = url.lastPathComponent
    } catch { message = error.localizedDescription }
  }
  private func schedule() {
    timer?.cancel()
    guard minutes > 0 else { return }
    let pause = Duration.seconds(minutes * 60)
    timer = Task { [weak self] in
      while !Task.isCancelled {
        try? await Task.sleep(for: pause)
        if !Task.isCancelled, let self, let url = self.images.randomElement() { self.set(url, on: NSScreen.screens) }
      }
    }
  }
}

struct Gallery: View {
  @Bindable var library: Library
  var body: some View {
    VStack {
      Button("Choose folder") { library.choose() }
      List(library.images, id: \.self) { url in
        Menu(url.lastPathComponent) {
          Button("All displays") { library.set(url, on: NSScreen.screens) }
          ForEach(NSScreen.screens, id: \.self) { screen in
            Button(screen.localizedName) { library.set(url, on: [screen]) }
          }
        }
      }
      Picker("Rotate", selection: $library.minutes) {
        Text("Off").tag(0); Text("Every 15 minutes").tag(15); Text("Hourly").tag(60)
      }
      Text(library.message).font(.caption)
      Button("Quit") { NSApp.terminate(nil) }
    }.padding(10).frame(width: 320, height: 400)
  }
}

@main struct WallpaperApp: App {
  @State private var library = Library()
  init() { NSApplication.shared.setActivationPolicy(.accessory) }
  var body: some Scene {
    MenuBarExtra("Wallpaper", systemImage: "photo") { Gallery(library: library) }.menuBarExtraStyle(.window)
  }
}
