// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "Lester",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "Lester",
            targets: ["Lester"]
        ),
    ],
    targets: [
        .target(
            name: "Lester",
            path: "Sources/Lester"
        ),
        .testTarget(
            name: "LesterTests",
            dependencies: ["Lester"],
            path: "Tests/LesterTests"
        ),
    ]
)
