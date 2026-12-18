// swift-tools-version:5.9
import PackageDescription

/// Draws a parsed Home Assistant dashboard with SwiftUI, and holds what a dashboard runs on while
/// it is shown: the live states, the actions its cards ask for, and the names of the things it
/// talks about.
///
/// It knows nothing of the app. What it needs from one (words, how an entity reads and which icon
/// it has, the server) is handed to its `DashboardContext`.
let package = Package(
    name: "HADashboardUI",
    platforms: [
        .iOS(.v16),
    ],
    products: [
        .library(name: "HADashboardUI", targets: ["HADashboardUI"]),
    ],
    dependencies: [
        .package(url: "https://github.com/bgoncal/HADashboardKit.git", from: "0.4.0"),
        .package(url: "https://github.com/home-assistant/HAKit.git", from: "0.4.21"),
        .package(url: "https://github.com/SFSafeSymbols/SFSafeSymbols", .upToNextMajor(from: "7.0.0")),
        .package(path: "../HADashboardRuntime"),
        .package(path: "../HADashboardStrategies"),
        .package(path: "../HADesignSystem"),
        .package(path: "../HAEntityDisplay"),
        .package(path: "../HAIconic"),
        .package(path: "../HAVocabulary"),
        // Test-only: the renderer's snapshot references. Pinned exactly so a minor release changing
        // how images are rendered or compared cannot fail every reference at once.
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", exact: "1.19.7"),
    ],
    targets: [
        .target(
            name: "HADashboardUI",
            dependencies: [
                "HADashboardKit",
                "HADashboardRuntime",
                "HADashboardStrategies",
                "HADesignSystem",
                "HAEntityDisplay",
                "HAIconic",
                "HAVocabulary",
                "SFSafeSymbols",
                .product(name: "HAKit", package: "HAKit"),
            ],
            path: "Sources"
        ),
        .testTarget(
            name: "HADashboardUITests",
            dependencies: [
                "HADashboardUI",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            path: "Tests",
            exclude: ["__Snapshots__"]
        ),
    ]
)
