import Foundation
import XCTest
@testable import OpenWolfCore

final class FileListTests: XCTestCase {
  func testFoldersComeFirst() throws {
    let root = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    try FileManager.default.createDirectory(at: root.appending(path: "z"), withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: root) }
    try Data("hi".utf8).write(to: root.appending(path: "a.txt"))
    XCTAssertEqual(try listFolder(root, hidden: false, bySize: false).map(\.name), ["z", "a.txt"])
  }
}
