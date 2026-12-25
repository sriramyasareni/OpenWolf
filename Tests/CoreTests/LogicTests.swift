import CoreGraphics
import XCTest
@testable import OpenWolfCore

final class LogicTests: XCTestCase {
  func testHistoryKeepsPinsAndDeduplicates() {
    var h = ClipHistory()
    h.add("a"); h.togglePin(h.clips[0].id)
    h.add("b", limit: 2); h.add("c", limit: 2); h.add("c", limit: 2)
    XCTAssertEqual(h.clips.map(\.text), ["c", "a"])
  }
  func testRightHalf() {
    let area = CGRect(x: 0, y: 25, width: 1000, height: 800)
    XCTAssertEqual(Tile.right.frame(in: area), CGRect(x: 500, y: 25, width: 500, height: 800))
  }
}
