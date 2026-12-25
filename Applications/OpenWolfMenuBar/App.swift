import SwiftUI
import AppKit
import OpenWolfCore

@main struct MenuBarApp: App {
  @State private var stats = SystemStats()
  @AppStorage("compact") private var compact = false
  init() { NSApplication.shared.setActivationPolicy(.accessory) }
  var body: some Scene {
    MenuBarExtra {
      Text("CPU \(stats.cpu)%")
      Text("Memory \(stats.memory)%")
      Text("Disk \(stats.diskFreeGB) GB free")
      if let battery = stats.battery { Text("Battery \(battery)%") }
      Divider()
      Toggle("Compact", isOn: $compact)
      Button("Quit") { NSApp.terminate(nil) }
    } label: {
      Text(compact ? "\(stats.cpu)%" : "CPU \(stats.cpu)% MEM \(stats.memory)%")
    }
  }
}
