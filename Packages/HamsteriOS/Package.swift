// swift-tools-version: 5.8
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "HamsteriOS",
  platforms: [
    .iOS(.v15),
  ],
  products: [
    .library(
      name: "HamsteriOS",
      targets: ["HamsteriOS"]),
  ],
  dependencies: [
    .package(url: "https://github.com/relatedcode/ProgressHUD.git", exact: "14.1.3"),
    .package(url: "https://github.com/imfuxiao/Runestone", exact: "0.5.206"),
    // .package(url: "https://github.com/imfuxiao/TreeSitterLanguages", exact: "0.1.203"),
    .package(url: "https://github.com/weichsel/ZIPFoundation.git", exact: "0.9.20"),
    .package(path: "../HamsterUIKit"),
    .package(path: "../HamsterKit"),
    .package(path: "../RimeKit"),
    .package(path: "../HamsterKeyboardKit"),
    .package(path: "../HamsterFileServer"),
  ],
  targets: [
    .target(
      name: "HamsteriOS",
      dependencies: [
        "Runestone",
        // .product(name: "TreeSitterLua", package: "TreeSitterLanguages"),
        // .product(name: "TreeSitterLuaQueries", package: "TreeSitterLanguages"),
        // .product(name: "TreeSitterLuaRunestone", package: "TreeSitterLanguages"),
        // .product(name: "TreeSitterYAML", package: "TreeSitterLanguages"),
        // .product(name: "TreeSitterYAMLQueries", package: "TreeSitterLanguages"),
        // .product(name: "TreeSitterYAMLRunestone", package: "TreeSitterLanguages"),
        "ProgressHUD",
        "ZIPFoundation",
        "HamsterUIKit",
        "HamsterKit",
        "HamsterKeyboardKit",
        .product(name: "RimeKit", package: "RimeKit"),
        "HamsterFileServer",
      ],
      path: "Sources",
      resources: [.process("Resources")]
    ),
    .testTarget(
      name: "HamsteriOSTests",
      dependencies: ["HamsteriOS"],
      path: "Tests"),
  ])
