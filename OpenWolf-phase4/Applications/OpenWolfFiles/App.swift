import Foundation
import SwiftUI
import AppKit
import QuickLook
import OpenWolfCore

struct Pane {
  var folder = FileManager.default.homeDirectoryForCurrentUser
  var selection: URL?
  var query = ""
  var entries: [Entry] = []
}

struct Browser: View {
  @State private var panes = [Pane(), Pane()]
  @State private var active = 0
  @State private var hidden = false
  @State private var bySize = false
  @State private var preview: URL?
  @State private var renaming = false
  @State private var newName = ""
  @State private var message: String?
  private let files = FileManager.default

  var body: some View {
    VStack(spacing: 6) {
      HStack {
        ForEach(["Home", "Desktop", "Documents", "Downloads"], id: \.self) { place in
          Button(place) {
            let home = files.homeDirectoryForCurrentUser
            open(place == "Home" ? home : home.appending(path: place), in: active)
          }
        }
        Spacer()
        Toggle("Hidden", isOn: $hidden)
        Toggle("Sort by size", isOn: $bySize)
      }
      HSplitView { pane(0); pane(1) }
      HStack {
        Button("Up ⌘↑") { open(panes[active].folder.deletingLastPathComponent(), in: active) }
          .keyboardShortcut(.upArrow, modifiers: .command)
        Button("Preview ⌘Y") { preview = panes[active].selection }.keyboardShortcut("y")
        Button("Copy to other ⌘D") { transfer(move: false) }.keyboardShortcut("d")
        Button("Move to other ⇧⌘M") { transfer(move: true) }.keyboardShortcut("m", modifiers: [.command, .shift])
        Button("Rename ⌘R") {
          guard let url = panes[active].selection else { return }
          newName = url.lastPathComponent
          renaming = true
        }.keyboardShortcut("r")
        Button("New folder ⇧⌘N") {
          attempt { try files.createDirectory(at: panes[active].folder.appending(path: "New Folder"), withIntermediateDirectories: false) }
        }.keyboardShortcut("n", modifiers: [.command, .shift])
        Button("Trash ⌘⌫") {
          if let url = panes[active].selection { attempt { try files.trashItem(at: url, resultingItemURL: nil) } }
        }.keyboardShortcut(.delete, modifiers: .command)
      }
      if let message { Text(message).foregroundStyle(.red) }
    }
    .padding(10)
    .frame(minWidth: 820, minHeight: 480)
    .quickLookPreview($preview)
    .alert("Rename", isPresented: $renaming) {
      TextField("Name", text: $newName)
      Button("Rename") {
        guard let url = panes[active].selection, !newName.isEmpty, !newName.contains("/") else { return }
        attempt { try files.moveItem(at: url, to: url.deletingLastPathComponent().appending(path: newName)) }
      }
      Button("Cancel", role: .cancel) {}
    }
    .onAppear { reload() }
    .onChange(of: hidden) { reload() }
    .onChange(of: bySize) { reload() }
  }

  private func pane(_ i: Int) -> some View {
    let shown = panes[i].entries.filter { panes[i].query.isEmpty || $0.name.localizedCaseInsensitiveContains(panes[i].query) }
    return VStack(alignment: .leading) {
      Text(panes[i].folder.path).font(.headline).lineLimit(1).truncationMode(.head)
        .foregroundStyle(active == i ? Color.accentColor : Color.primary)
      TextField("Filter", text: $panes[i].query)
      List(shown, selection: $panes[i].selection) { entry in
        HStack {
          Image(nsImage: NSWorkspace.shared.icon(forFile: entry.url.path)).resizable().frame(width: 16, height: 16)
          Text(entry.name)
          Spacer()
          if !entry.isFolder { Text(entry.size.formatted(.byteCount(style: .file))).foregroundStyle(.secondary) }
        }
      }
      .contextMenu(forSelectionType: URL.self, menu: { _ in }, primaryAction: { urls in
        guard let url = urls.first else { return }
        active = i
        if panes[i].entries.first(where: { $0.url == url })?.isFolder == true { open(url, in: i) }
        else { NSWorkspace.shared.open(url) }
      })
      .onChange(of: panes[i].selection) { if panes[i].selection != nil { active = i } }
    }.frame(minWidth: 380)
  }

  private func open(_ folder: URL, in i: Int) {
    panes[i].folder = folder
    panes[i].selection = nil
    panes[i].query = ""
    active = i
    reload()
  }
  private func reload() {
    for i in panes.indices {
      do { panes[i].entries = try listFolder(panes[i].folder, hidden: hidden, bySize: bySize) }
      catch { panes[i].entries = []; message = error.localizedDescription }
    }
  }
  private func attempt(_ action: () throws -> Void) {
    do { try action(); message = nil } catch { message = error.localizedDescription }
    reload()
  }
  private func transfer(move: Bool) {
    guard let url = panes[active].selection else { return }
    let target = panes[1 - active].folder.appending(path: url.lastPathComponent)
    attempt {
      if move { try files.moveItem(at: url, to: target) } else { try files.copyItem(at: url, to: target) }
    }
  }
}

@main struct FilesApp: App {
  var body: some Scene {
    WindowGroup("OpenWolf Files") {
      Browser().onAppear { NSApp.setActivationPolicy(.regular); NSApp.activate() }
    }
  }
}
