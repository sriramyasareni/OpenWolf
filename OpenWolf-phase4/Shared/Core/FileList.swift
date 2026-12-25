import Foundation

public struct Entry: Identifiable, Sendable {
  public let url: URL
  public let isFolder: Bool
  public let size: Int
  public var id: URL { url }
  public var name: String { url.lastPathComponent }
}

/// Folders first, then by name or by size (largest first).
public func listFolder(_ folder: URL, hidden: Bool, bySize: Bool) throws -> [Entry] {
  let keys: [URLResourceKey] = [.isDirectoryKey, .fileSizeKey]
  let urls = try FileManager.default.contentsOfDirectory(
    at: folder, includingPropertiesForKeys: keys, options: hidden ? [] : [.skipsHiddenFiles])
  let entries = urls.map { url in
    let values = try? url.resourceValues(forKeys: Set(keys))
    return Entry(url: url, isFolder: values?.isDirectory ?? false, size: values?.fileSize ?? 0)
  }
  return entries.sorted { a, b in
    if a.isFolder != b.isFolder { return a.isFolder }
    if bySize && a.size != b.size { return a.size > b.size }
    return a.name.localizedStandardCompare(b.name) == .orderedAscending
  }
}
