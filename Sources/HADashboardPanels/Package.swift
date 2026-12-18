// swift-tools-version:5.9
import PackageDescription

/// The built-in pages a Home Assistant server offers besides its dashboards, drawn natively: the
/// calendar, the to-do lists, the energy dashboard, history, the logbook, the map, and the
/// settings pages for updates, repairs and discovered devices.
///
/// It knows nothing of the app. The pages read and change the server through a
/// ``DashboardPanelsHost`` the app provides, say their words through ``DashboardPanelStrings``
/// (English unless the host translates them), and take the bar items the host wants beside their
/// own.
let package = Package(
    name: "HADashboardPanels",
    platforms: [
        .iOS("16.4"),
    ],
    products: [
        .library(name: "HADashboardPanels", targets: ["HADashboardPanels"]),
    ],
    dependencies: [
        .package(url: "https://github.com/home-assistant/HAKit.git", from: "0.4.21"),
        .package(url: "https://github.com/SFSafeSymbols/SFSafeSymbols", .upToNextMajor(from: "7.0.0")),
        .package(path: "../HADashboardUI"),
        // Test-only: the pages' snapshot references. Pinned exactly so a minor release changing how
        // images are rendered or compared cannot fail every reference at once.
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", exact: "1.19.7"),
    ],
    targets: [
        .target(
            name: "HADashboardPanels",
            dependencies: [
                .product(name: "HAKit", package: "HAKit"),
                "SFSafeSymbols",
                .product(name: "HADashboardUI", package: "HADashboardUI"),
            ],
            path: "Sources"
        ),
        .testTarget(
            name: "HADashboardPanelsTests",
            dependencies: [
                "HADashboardPanels",
                "SFSafeSymbols",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            path: "Tests",
            exclude: ["__Snapshots__"]
        ),
    ]
)
