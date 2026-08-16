// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "FoodLinkCore",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "FoodLinkCore",
            targets: ["FoodLinkCore"]
        )
    ],
    targets: [
        .target(
            name: "FoodLinkCore"
        ),
        .testTarget(
            name: "FoodLinkCoreTests",
            dependencies: ["FoodLinkCore"]
        )
    ]
)
