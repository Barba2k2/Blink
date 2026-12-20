// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "BlinkCore",
  defaultLocalization: "en",
  platforms: [.macOS(.v14), .iOS(.v17)],
  products: [
    .library(name: "BlinkCore", targets: ["BlinkCore"])
  ],
  targets: [
    .target(name: "BlinkCore", resources: [.process("Resources")]),
    .testTarget(name: "BlinkCoreTests", dependencies: ["BlinkCore"])
  ],
  swiftLanguageModes: [.v6]
)
