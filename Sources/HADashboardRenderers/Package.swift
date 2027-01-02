// swift-tools-version:5.9
import PackageDescription

/// What draws a dashboard, one library per kind of screen:
///
/// - `HADashboardUIKit` draws a dashboard with SwiftUI on an iPhone, an iPad and a Mac.
/// - `HADashboardPanelsKit` draws the built-in pages beside the dashboards: calendar, to-do lists, energy, history,
///   logbook, map, settings.
/// - `HADashboardTVKit` draws a dashboard on an Apple TV, for a remote instead of a finger.
/// - `HADashboardWatchKit` draws a dashboard on an Apple Watch.
///
/// They draw what [HADashboardKit](https://github.com/bgoncal/HADashboardKit) reads and keeps up to date, and know
/// nothing of the app: what they need from it is handed to them. See `Docs/`. Their tests are in the project's own
/// bundles (`Tests/Dashboards`, `Tests/TV/Dashboard`, `Tests/WatchAppTests/Dashboard`): the project's schemes run no
/// test target of a local package.
let package = Package(
    name: "HADashboardRenderers",
    platforms: [
        .iOS("16.4"),
        .tvOS(.v17),
        .watchOS(.v9),
    ],
    products: [
        .library(name: "HADashboardUIKit", targets: ["HADashboardUIKit"]),
        .library(name: "HADashboardPanelsKit", targets: ["HADashboardPanelsKit"]),
        .library(name: "HADashboardTVKit", targets: ["HADashboardTVKit"]),
        .library(name: "HADashboardWatchKit", targets: ["HADashboardWatchKit"]),
    ],
    dependencies: [
        // The Xcode project pins this one to a commit, which is the one used: the version here only names it.
        .package(url: "https://github.com/bgoncal/HADashboardKit.git", from: "0.35.1"),
        .package(url: "https://github.com/home-assistant/HAKit.git", from: "0.4.22"),
        // Pinned to a commit in the Xcode project as well.
        .package(url: "https://github.com/bgoncal/HADesignSystemKit.git", from: "0.20.0"),
        .package(url: "https://github.com/bgoncal/HAIconicKit.git", from: "0.2.0"),
        .package(url: "https://github.com/bgoncal/HAVocabularyKit.git", from: "0.2.0"),
        .package(url: "https://github.com/SFSafeSymbols/SFSafeSymbols", .upToNextMajor(from: "7.0.0")),
    ],
    targets: [
        .target(
            name: "HADashboardUIKit",
            dependencies: [
                .product(name: "HADashboardKit", package: "HADashboardKit"),
                .product(name: "HADashboardRuntimeKit", package: "HADashboardKit"),
                .product(name: "HADashboardStrategiesKit", package: "HADashboardKit"),
                "HADesignSystemKit",
                .product(name: "HAEntityDisplayKit", package: "HADashboardKit"),
                .product(name: "HAKit", package: "HAKit"),
                "HAIconicKit",
                "HAVocabularyKit",
                "SFSafeSymbols",
            ]
        ),

        .target(
            name: "HADashboardPanelsKit",
            dependencies: [
                "HADashboardUIKit",
                .product(name: "HAKit", package: "HAKit"),
                "SFSafeSymbols",
            ]
        ),

        // Its files are empty anywhere but on tvOS, so that the package still builds for the other platforms.
        .target(
            name: "HADashboardTVKit",
            dependencies: [
                .product(name: "HADashboardRuntimeKit", package: "HADashboardKit"),
                "SFSafeSymbols",
            ]
        ),

        // Its files are empty anywhere but on watchOS.
        .target(
            name: "HADashboardWatchKit",
            dependencies: [
                .product(name: "HADashboardRuntimeKit", package: "HADashboardKit"),
                "SFSafeSymbols",
            ]
        ),
    ]
)
