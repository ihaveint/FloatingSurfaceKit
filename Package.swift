// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "FloatingSurfaceKit",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "FloatingSurfaceKit",
            targets: ["FloatingSurfaceKit"]
        )
    ],
    targets: [
        .target(name: "FloatingSurfaceKit")
    ]
)
