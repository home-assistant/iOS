// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "HADashboardRuntime",
    platforms: [
        .iOS(.v16),
        .watchOS(.v9),
        .tvOS(.v16),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "HADashboardRuntime", targets: ["HADashboardRuntime"]),
    ],
    dependencies: [
        .package(url: "https://github.com/bgoncal/HADashboardKit.git", from: "0.4.0"),
        .package(url: "https://github.com/home-assistant/HAKit.git", from: "0.4.21"),
        .package(path: "../HADashboardStrategies"),
        .package(path: "../HAEntityDisplay"),
        .package(path: "../HAIconic"),
        .package(path: "../HAVocabulary"),
        // Test-only: the snapshot references of what the runtime works out. Pinned exactly so a
        // minor release changing how values are written cannot fail every reference at once.
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", exact: "1.19.7"),
    ],
    targets: [
        .target(
            name: "HADashboardRuntime",
            dependencies: [
                "HADashboardKit",
                "HADashboardStrategies",
                "HAEntityDisplay",
                "HAIconic",
                "HAVocabulary",
                .product(name: "HAKit", package: "HAKit"),
            ],
            path: "Sources"
        ),
        .testTarget(
            name: "HADashboardRuntimeTests",
            dependencies: [
                "HADashboardRuntime",
                "HAEntityDisplay",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            path: "Tests",
            exclude: ["__Snapshots__"]
        ),
    ]
)
