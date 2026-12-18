// swift-tools-version:5.9
import PackageDescription

/// The Material Design Icons font the Home Assistant frontend draws its `mdi:` icons with, every icon
/// as a `MaterialDesignIcons` value, the few brand logos the frontend bundles itself, and the drawing
/// of either into an image. UIKit only, so the app, its extensions and the watch can all use it.
let package = Package(
    name: "HAIconic",
    platforms: [
        .iOS(.v16),
        .watchOS(.v9),
    ],
    products: [
        .library(name: "HAIconic", targets: ["HAIconic"]),
    ],
    dependencies: [
        // Test-only: the snapshot references. Pinned exactly so a minor release changing how images
        // are rendered or compared cannot fail every reference at once.
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", exact: "1.19.7"),
    ],
    targets: [
        .target(
            name: "HAIconic",
            path: "Sources",
            resources: [
                .copy("Resources/MaterialDesignIcons.ttf"),
            ]
        ),
        .testTarget(
            name: "HAIconicTests",
            dependencies: [
                "HAIconic",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            path: "Tests",
            exclude: ["__Snapshots__"]
        ),
    ]
)
