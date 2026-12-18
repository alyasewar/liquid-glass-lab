// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "LiquidGlassLab",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .executable(
            name: "LiquidGlassLabApp",
            targets: ["LiquidGlassLabApp"]
        ),
        .library(
            name: "LiquidGlassLab",
            targets: ["LiquidGlassLab"]
        )
    ],
    targets: [
        .target(
            name: "LiquidGlassLab"
        ),
        .executableTarget(
            name: "LiquidGlassLabApp",
            dependencies: ["LiquidGlassLab"]
        )
    ]
)
