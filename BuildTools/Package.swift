// swift-tools-version:5.9

import PackageDescription

let package = Package(
    name: "BuildTools",
    platforms: [
        .macOS(.v12),
    ],
    dependencies: [
        .package(url: "https://github.com/nicklockwood/SwiftFormat", exact: "0.53.1"),
        .package(url: "https://github.com/SwiftGen/SwiftGen", exact: "6.5.1"),
        // Pin SwiftGen's template engine to what 6.5.1 shipped with; newer Stencil
        // changed whitespace trimming and corrupts the generated code.
        .package(url: "https://github.com/kylef/Stencil.git", exact: "0.14.1"),
        .package(url: "https://github.com/SwiftGen/StencilSwiftKit.git", exact: "2.8.0"),
    ],
    targets: [
        .binaryTarget(
            name: "SwiftLintBinary",
            url: "https://github.com/realm/SwiftLint/releases/download/0.54.0/SwiftLintBinary-macos.artifactbundle.zip",
            checksum: "963121d6babf2bf5fd66a21ac9297e86d855cbc9d28322790646b88dceca00f1"
        ),
        .binaryTarget(
            name: "PeripheryBinary",
            url: "https://github.com/peripheryapp/periphery/releases/download/3.8.0/periphery-3.8.0.artifactbundle.zip",
            checksum: "a9c7bfb1483dde1f4b660bc64183161fde3b519b7392add51ec8fe8b846cf494"
        ),
        .target(name: "BuildTools"),
    ]
)
