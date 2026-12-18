// swift-tools-version:5.9
import PackageDescription

/// The words Home Assistant uses for its entities: domains, actions, device classes, states and the
/// feature flags of each kind of entity, as the server and the frontend spell them. Foundation only,
/// so that anything that talks about entities can depend on it without taking on a database or a UI.
let package = Package(
    name: "HAVocabulary",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
        .watchOS(.v9),
    ],
    products: [
        .library(name: "HAVocabulary", targets: ["HAVocabulary"]),
    ],
    dependencies: [
        // For the tests only, at the version the app resolves.
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", exact: "1.19.7"),
    ],
    targets: [
        .target(name: "HAVocabulary", path: "Sources"),
        .testTarget(
            name: "HAVocabularyTests",
            dependencies: [
                "HAVocabulary",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            path: "Tests",
            exclude: ["__Snapshots__"]
        ),
    ]
)
