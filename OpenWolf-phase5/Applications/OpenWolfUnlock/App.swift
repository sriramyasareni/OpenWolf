import Foundation
import Security
import LocalAuthentication
import Observation
import SwiftUI
import AppKit

@MainActor @Observable final class Vault {
  var unlocked = false
  var note = ""
  var message: String?
  private let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                      kSecAttrService as String: "org.openwolf.unlock",
                                      kSecAttrAccount as String: "note"]

  var support: String {
    let context = LAContext()
    let touch = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
    return touch ? "Touch ID is available." : "Touch ID is not available. macOS can ask for your password instead."
  }
  func unlock() {
    LAContext().evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "open your private note") { @Sendable ok, error in
      let text = error?.localizedDescription
      Task { @MainActor in
        self.message = text
        if ok { self.load() }
      }
    }
  }
  private func load() {
    var request = query
    request[kSecReturnData as String] = true
    var result: CFTypeRef?
    let status = SecItemCopyMatching(request as CFDictionary, &result)
    // Stay locked on a failed read, so that saving cannot replace the stored note.
    guard status == errSecSuccess || status == errSecItemNotFound else { message = "Keychain error \(status)"; return }
    note = (result as? Data).map { String(decoding: $0, as: UTF8.self) } ?? ""
    unlocked = true
  }
  func lock() {
    guard unlocked else { return }
    let data = [kSecValueData as String: Data(note.utf8)]
    var status = SecItemUpdate(query as CFDictionary, data as CFDictionary)
    if status == errSecItemNotFound {
      status = SecItemAdd(query.merging(data) { a, _ in a } as CFDictionary, nil)
    }
    guard status == errSecSuccess else { message = "Could not save: \(status)"; return }
    note = ""
    unlocked = false
  }
}

struct VaultView: View {
  @State private var vault = Vault()
  var body: some View {
    VStack(spacing: 12) {
      if vault.unlocked {
        TextEditor(text: $vault.note)
        Button("Save and lock") { vault.lock() }
      } else {
        Image(systemName: "touchid").font(.system(size: 56))
        Text(vault.support)
        Button("Unlock private note") { vault.unlock() }
      }
      if let message = vault.message { Text(message).foregroundStyle(.red) }
    }
    .padding(20)
    .frame(width: 420, height: 300)
    .onReceive(NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification)) { _ in vault.lock() }
    .onDisappear { vault.lock() }
    .onReceive(NotificationCenter.default.publisher(for: NSApplication.willTerminateNotification)) { _ in vault.lock() }
  }
}

@main struct UnlockApp: App {
  var body: some Scene {
    Window("OpenWolf Unlock", id: "main") {
      VaultView().onAppear { NSApp.setActivationPolicy(.regular); NSApp.activate() }
    }.windowResizability(.contentSize)
  }
}
