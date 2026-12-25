// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "Opaline",
  platforms: [.iOS(.v26)],
  products: [.library(name: "Opaline", targets: ["Opaline"])],
  targets: [
    .target(
      name: "Opaline",
      exclude: ["Shaders/noise.h", "Shaders/optics.h"],
      resources: [.process("Shaders"), .process("Fonts")]
    ),
    .testTarget(name: "OpalineTests", dependencies: ["Opaline"]),
  ]
)
