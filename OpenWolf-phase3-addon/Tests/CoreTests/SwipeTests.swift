import XCTest
@testable import OpenWolfCore

final class SwipeTests: XCTestCase {
  func testDirections() {
    XCTAssertEqual(Swipe.detect(x: 80, y: 10), .right)
    XCTAssertEqual(Swipe.detect(x: -5, y: -70), .up)
    XCTAssertNil(Swipe.detect(x: 20, y: 20))
  }
}
