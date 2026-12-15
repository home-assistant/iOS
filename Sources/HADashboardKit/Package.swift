// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "HADashboardKit",
    platforms: [
        .iOS(.v16),
        // Only so the package builds and tests on the host with `swift build` / `swift test`.
        .macOS(.v13),
    ],
    products: [
        .library(name: "HADashboardKit", targets: ["HADashboardKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/jpsim/Yams.git", .upToNextMajor(from: "6.0.0")),
    ],
    targets: [
        .target(
            name: "HADashboardKit",
            dependencies: ["Yams"],
            path: "Sources"
        ),
    ]
)
