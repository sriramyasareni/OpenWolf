import Foundation
import CoreGraphics


public struct Clip: Codable, Identifiable, Sendable {
  public var id = UUID()
  public var text: String
  public var pinned = false
}

public struct ClipHistory: Codable, Sendable {
  public private(set) var clips: [Clip] = []
  public init() {}
  public mutating func add(_ text: String, limit: Int = 200) {
    guard !text.isEmpty else { return }
    let old = clips.first { $0.text == text }
    clips.removeAll { $0.text == text }
    clips.insert(old ?? Clip(text: text), at: 0)
    var room = limit - clips.filter(\.pinned).count
    clips = clips.filter { if $0.pinned { return true }; room -= 1; return room >= 0 }
  }
  public mutating func togglePin(_ id: UUID) {
    if let i = clips.firstIndex(where: { $0.id == id }) { clips[i].pinned.toggle() }
  }
  public mutating func remove(_ id: UUID) { clips.removeAll { $0.id == id } }
  public mutating func clear() { clips = [] }
}

public enum Tile: String, CaseIterable, Sendable {
  case left = "Left half", right = "Right half", top = "Top half", bottom = "Bottom half", full = "Fill screen"
  case topLeft = "Top left", topRight = "Top right", bottomLeft = "Bottom left", bottomRight = "Bottom right"
  case firstThird = "Left third", middleThird = "Middle third", lastThird = "Right third"

  private var unit: (x: Double, y: Double, w: Double, h: Double) {
    switch self {
    case .left: (0, 0, 0.5, 1)
    case .right: (0.5, 0, 0.5, 1)
    case .top: (0, 0, 1, 0.5)
    case .bottom: (0, 0.5, 1, 0.5)
    case .full: (0, 0, 1, 1)
    case .topLeft: (0, 0, 0.5, 0.5)
    case .topRight: (0.5, 0, 0.5, 0.5)
    case .bottomLeft: (0, 0.5, 0.5, 0.5)
    case .bottomRight: (0.5, 0.5, 0.5, 0.5)
    case .firstThird: (0, 0, 1.0 / 3, 1)
    case .middleThird: (1.0 / 3, 0, 1.0 / 3, 1)
    case .lastThird: (2.0 / 3, 0, 1.0 / 3, 1)
    }
  }

  /// `area` uses top-left origin, as the Accessibility API does.
  public func frame(in area: CGRect) -> CGRect {
    let part = unit
    let x: CGFloat = area.minX + area.width * CGFloat(part.x)
    let y: CGFloat = area.minY + area.height * CGFloat(part.y)
    let width: CGFloat = area.width * CGFloat(part.w)
    let height: CGFloat = area.height * CGFloat(part.h)
    return CGRect(x: x, y: y, width: width, height: height)
  }
}

