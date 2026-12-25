import SwiftUI
import AppKit
import DesignSystem

@main struct ControlCenterApp: App {
  @AppStorage("theme") private var theme = Theme.system
  var body: some Scene {
    WindowGroup("OpenWolf Control Center") {
      RootView()
        .preferredColorScheme(theme.scheme)
        .tint(Wolf.amber)
        .frame(minWidth: 760, minHeight: 500)
        .onAppear {
          NSApp.setActivationPolicy(.regular)
          NSApp.activate()
        }
    }
  }
}
