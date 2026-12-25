import XCTest
@testable import OpenWolfCore

final class CatalogTests: XCTestCase {
  func testTenUniqueApps() {
    XCTAssertEqual(WolfApp.all.count, 10)
    XCTAssertEqual(Set(WolfApp.all.map(\.bundleID)).count, 10)
  }
  func testSearch() {
    XCTAssertEqual(WolfApp.search("TILES").map(\.id), ["tiles"])
    XCTAssertEqual(WolfApp.search("").count, 10)
    XCTAssertTrue(WolfApp.search("zzz").isEmpty)
  }
}
