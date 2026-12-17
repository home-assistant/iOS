// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "HADashboardStrategies",
    platforms: [
        .iOS(.v16),
        // Only so the package builds and tests on the host with `swift build` / `swift test`.
        .macOS(.v13),
        .watchOS(.v9),
        .tvOS(.v16),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "HADashboardStrategies", targets: ["HADashboardStrategies"]),
    ],
    dependencies: [
        .package(url: "https://github.com/bgoncal/HADashboardKit.git", from: "0.4.0"),
    ],
    targets: [
        .target(
            name: "HADashboardStrategies",
            dependencies: ["HADashboardKit"],
            path: "Sources"
        ),
    ]
)
