// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "HAEntityDisplay",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
        .watchOS(.v9),
        .tvOS(.v16),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "HAEntityDisplay", targets: ["HAEntityDisplay"]),
    ],
    targets: [
        .target(
            name: "HAEntityDisplay",
            path: "Sources"
        ),
        .testTarget(
            name: "HAEntityDisplayTests",
            dependencies: ["HAEntityDisplay"],
            path: "Tests"
        ),
    ]
)
