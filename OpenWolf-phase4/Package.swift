// swift-tools-version: 6.0
import PackageDescription
func app(_ name: String) -> Target {
  .executableTarget(name: name, dependencies: ["OpenWolfCore", "DesignSystem"], path: "Applications/OpenWolf\(name)")
}
let package = Package(
  name: "OpenWolf",
  platforms: [.macOS(.v14)],
  targets: [
    .target(name: "OpenWolfCore", path: "Shared/Core"),
    .target(name: "DesignSystem", path: "Shared/DesignSystem"),
    app("ControlCenter"), app("Clipboard"), app("Tiles"), app("Widgets"), app("MenuBar"),
    app("Wallpaper"), app("Dock"), app("Island"), app("Trackpad"), app("Files"), app("Unlock"),
    .testTarget(name: "CoreTests", dependencies: ["OpenWolfCore"], path: "Tests/CoreTests")
  ])
