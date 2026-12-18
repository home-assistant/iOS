// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "HADesignSystem",
    platforms: [
        .iOS(.v16),
        // A minimum only, for a package beside it that builds on macOS to resolve: the components draw
        // with UIKit.
        .macOS(.v13),
        .watchOS(.v9),
    ],
    products: [
        .library(name: "HADesignSystem", targets: ["HADesignSystem"]),
        // Every component with its variants, to browse and to snapshot: not part of the library.
        .library(name: "HADesignSystemGallery", targets: ["HADesignSystemGallery"]),
    ],
    dependencies: [
        .package(url: "https://github.com/SFSafeSymbols/SFSafeSymbols", .upToNextMajor(from: "7.0.0")),
        .package(path: "../HAIconic"),
        // Test-only: the gallery snapshot references. Pinned exactly so a minor release changing how
        // images are rendered or compared cannot fail every reference at once.
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", exact: "1.19.7"),
    ],
    targets: [
        .target(
            name: "HADesignSystem",
            dependencies: ["SFSafeSymbols", "HAIconic"],
            path: "Sources"
        ),
        .target(
            name: "HADesignSystemGallery",
            dependencies: ["HADesignSystem", "SFSafeSymbols", "HAIconic"],
            path: "Gallery"
        ),
        .testTarget(
            name: "HADesignSystemTests",
            dependencies: [
                "HADesignSystem",
                "HADesignSystemGallery",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            path: "Tests",
            exclude: ["__Snapshots__"]
        ),
    ]
)
