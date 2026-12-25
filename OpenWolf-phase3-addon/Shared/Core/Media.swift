import AppKit

@MainActor public enum Music {
  /// command: "playpause", "next track" or "previous track". Does nothing if Music is closed.
  public static func send(_ command: String) {
    guard !NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.Music").isEmpty else { return }
    NSAppleScript(source: "tell application \"Music\" to \(command)")?.executeAndReturnError(nil)
  }
}

public enum Swipe: String, CaseIterable, Sendable {
  case left, right, up, down
  /// x grows to the right and y grows downward, following the fingers.
  public static func detect(x: Double, y: Double, threshold: Double = 60) -> Swipe? {
    guard max(abs(x), abs(y)) >= threshold else { return nil }
    if abs(x) > abs(y) { return x > 0 ? .right : .left }
    return y > 0 ? .down : .up
  }
}
