// swift-tools-version:5.9
import PackageDescription

/// What draws a dashboard, one library per kind of screen:
///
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
        .library(name: "HADashboardPanelsKit", targets: ["HADashboardPanelsKit"]),
        .library(name: "HADashboardTVKit", targets: ["HADashboardTVKit"]),
        .library(name: "HADashboardWatchKit", targets: ["HADashboardWatchKit"]),
    ],
    dependencies: [
        // The Xcode project pins this one to a commit, which is the one used: the version here only names it.
        .package(url: "https://github.com/bgoncal/HADashboardKit.git", from: "0.35.1"),
        .package(url: "https://github.com/home-assistant/HAKit.git", from: "0.4.21"),
        .package(url: "https://github.com/SFSafeSymbols/SFSafeSymbols", .upToNextMajor(from: "7.0.0")),
    ],
    targets: [
        .target(
            name: "HADashboardPanelsKit",
            dependencies: [
                .product(name: "HADashboardUIKit", package: "HADashboardKit"),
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
