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
            dependencies: ["HADashboardRuntime"],
            path: "Tests"
        ),
    ]
)
