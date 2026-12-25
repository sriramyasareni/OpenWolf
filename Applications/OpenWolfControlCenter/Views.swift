import SwiftUI
import AppKit
import ServiceManagement
import OpenWolfCore
import DesignSystem

enum Page: String, CaseIterable, Identifiable {
  case apps = "Applications", permissions = "Permissions", settings = "Settings"
  var id: Self { self }
}

struct RootView: View {
  @State private var page: Page? = .apps
  var body: some View {
    NavigationSplitView {
      List(Page.allCases, selection: $page) { Text($0.rawValue).tag($0) }
    } detail: {
      switch page ?? .apps {
      case .apps: AppsView()
      case .permissions: PermissionsView()
      case .settings: SettingsPage()
      }
    }
  }
}

struct AppsView: View {
  @State private var query = ""
  @State private var error: String?
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 16) {
        Text("Your Mac. Your Workspace. Your Freedom.").font(.title2.bold())
        Text("\(ProcessInfo.processInfo.operatingSystemVersionString), \(ProcessInfo.processInfo.physicalMemory / 1_073_741_824) GB memory")
          .foregroundStyle(.secondary)
        if let error { Text(error).foregroundStyle(.red) }
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 230))]) {
          ForEach(WolfApp.search(query)) { card($0) }
        }
      }.padding(24)
    }
    .searchable(text: $query, prompt: "Search applications")
  }

  private func card(_ app: WolfApp) -> some View {
    let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: app.bundleID)
    return VStack(alignment: .leading, spacing: 8) {
      Label(app.name, systemImage: app.symbol).font(.headline)
      Text(app.summary)
      Text(app.limit).font(.caption).foregroundStyle(.secondary)
      if let url {
        Button("Open \(app.name)") {
          NSWorkspace.shared.openApplication(at: url, configuration: .init()) { _, failure in
            let message = failure?.localizedDescription
            Task { @MainActor in error = message }
          }
        }
      } else {
        Text("Not installed, planned for phase \(app.phase)").font(.caption)
      }
    }
    .frame(minHeight: 120, alignment: .top)
    .glassCard()
  }
}

struct PermissionsView: View {
  @State private var trusted = AXIsProcessTrusted()
  var body: some View {
    Form {
      LabeledContent("Accessibility for Control Center", value: trusted ? "Allowed" : "Not allowed")
      Text("Window management needs this. Each app asks for its own permission, and Control Center works without it.")
      Button("Ask for Accessibility access") {
        _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
      }
    }
    .formStyle(.grouped)
    .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
      trusted = AXIsProcessTrusted()
    }
  }
}

struct SettingsPage: View {
  @AppStorage("theme") private var theme = Theme.system
  @State private var atLogin = SMAppService.mainApp.status == .enabled
  @State private var error: String?
  var body: some View {
    Form {
      Picker("Theme", selection: $theme) {
        ForEach(Theme.allCases) { Text($0.rawValue.capitalized).tag($0) }
      }
      Toggle("Open at login", isOn: Binding(get: { atLogin }, set: { setLogin($0) }))
      if let error { Text(error).foregroundStyle(.red) }
      Text("OpenWolf makes no network requests and collects no data.")
    }.formStyle(.grouped)
  }

  private func setLogin(_ on: Bool) {
    do {
      if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
      error = nil
    } catch {
      self.error = "Could not change the login item: \(error.localizedDescription). Build the .app first."
    }
    atLogin = SMAppService.mainApp.status == .enabled
  }
}
