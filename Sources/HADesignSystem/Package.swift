// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "HADesignSystem",
    platforms: [
        .iOS(.v16),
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
            dependencies: ["HADesignSystem"],
            path: "Tests"
        ),
    ]
)
