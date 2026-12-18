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
    dependencies: [
        // For the tests only, at the version the app resolves.
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", exact: "1.19.7"),
    ],
    targets: [
        .target(
            name: "HAEntityDisplay",
            path: "Sources"
        ),
        .testTarget(
            name: "HAEntityDisplayTests",
            dependencies: [
                "HAEntityDisplay",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            path: "Tests",
            exclude: ["__Snapshots__"]
        ),
    ]
)
