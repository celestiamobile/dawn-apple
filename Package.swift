// swift-tools-version:6.1

import PackageDescription

let package = Package(
    name: "Dawn",
    platforms: [
        .iOS(.v16),
        .macCatalyst(.v16),
        .macOS(.v13),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "Dawn", targets: ["libDawn"]),
    ],
    targets: [
        .binaryTarget(
            name: "libDawn",
            url: "https://github.com/celestiamobile/dawn-apple/releases/download/1.0.3/libDawn.xcframework.zip",
            checksum: "d4bfe86b1cabeeca22a1b4f117585aea73e724088670ee2b4b234e2ec68df189"
        ),
    ]
)
