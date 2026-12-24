// swift-tools-version: 5.9

import PackageDescription

let package = Package(
  name: "inkmind_media",
  platforms: [
    .iOS("15.0")
  ],
  products: [
    .library(name: "inkmind-media", targets: ["inkmind_media"])
  ],
  dependencies: [
    .package(name: "FlutterFramework", path: "../FlutterFramework")
  ],
  targets: [
    .target(
      name: "inkmind_media",
      dependencies: [
        .product(name: "FlutterFramework", package: "FlutterFramework")
      ]
    )
  ]
)
