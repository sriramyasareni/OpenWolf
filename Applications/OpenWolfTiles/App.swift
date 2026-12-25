import SwiftUI
import AppKit
import OpenWolfCore

@MainActor func snap(_ tile: Tile) {
  guard AXIsProcessTrusted() else {
    _ = AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary); return
  }
  guard let pid = NSWorkspace.shared.frontmostApplication?.processIdentifier else { return }
  var ref: CFTypeRef?
  AXUIElementCopyAttributeValue(AXUIElementCreateApplication(pid), kAXFocusedWindowAttribute as CFString, &ref)
  guard let ref else { return }
  let window = ref as! AXUIElement
  var point = CGPoint.zero
  var value: CFTypeRef?
  AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &value)
  if let value { AXValueGetValue(value as! AXValue, .cgPoint, &point) }
  let height = NSScreen.screens.first?.frame.height ?? 0
  let areas = NSScreen.screens.map { s in
    let v = s.visibleFrame
    return CGRect(x: v.minX, y: height - v.maxY, width: v.width, height: v.height)
  }
  guard let area = areas.first(where: { $0.insetBy(dx: -8, dy: -40).contains(point) }) ?? areas.first else { return }
  var frame = tile.frame(in: area)
  guard let origin = AXValueCreate(.cgPoint, &frame.origin), let size = AXValueCreate(.cgSize, &frame.size) else { return }
  AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, origin)
  AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, size)
}

final class Delegate: NSObject, NSApplicationDelegate {
  func applicationDidFinishLaunching(_ notification: Notification) {
    NSApp.setActivationPolicy(.accessory)
    // Control + Option + arrows or Return
    let keys: [UInt16: Tile] = [123: .left, 124: .right, 126: .top, 125: .bottom, 36: .full]
    NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { event in
      let flags = event.modifierFlags.intersection([.control, .option, .command, .shift])
      guard flags == [.control, .option], let tile = keys[event.keyCode] else { return }
      MainActor.assumeIsolated { snap(tile) }
    }
  }
}

@main struct TilesApp: App {
  @NSApplicationDelegateAdaptor(Delegate.self) private var delegate
  var body: some Scene {
    MenuBarExtra("Tiles", systemImage: "rectangle.split.2x1") {
      ForEach(Tile.allCases, id: \.self) { tile in Button(tile.rawValue) { snap(tile) } }
      Divider()
      Button("Quit") { NSApp.terminate(nil) }
    }
  }
}
