import Foundation
import Testing

/// The runtime is what every renderer shares, so it knows how none of them draws: no UI
/// framework, no design system, no app.
struct RuntimeBoundaryTests {
    private static let forbidden = [
        "SwiftUI", "UIKit", "AppKit", "WatchKit", "CarPlay", "WidgetKit", "HADesignSystem", "HADashboardUI", "Shared",
    ]

    @Test func noSourceFileImportsAUIFrameworkTheDesignSystemOrTheApp() throws {
        let tests = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        // Beside the tests in the runtime's own package; in `Sources/HADashboardRuntime` where it is
        // published as a target of HADashboardKit.
        let sources = try #require([
            tests.deletingLastPathComponent().appendingPathComponent("Sources"),
            tests.deletingLastPathComponent().deletingLastPathComponent()
                .appendingPathComponent("Sources/HADashboardRuntime"),
        ].first { FileManager.default.fileExists(atPath: $0.path) })
        let files = try #require(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
            .compactMap { $0 as? URL }
            .filter { $0.pathExtension == "swift" }
        // Read from the checkout the tests were built from: with none of it to read, nothing is checked.
        #expect(!files.isEmpty)

        var offences: [String] = []
        for file in files {
            for line in try String(contentsOf: file, encoding: .utf8).split(separator: "\n") {
                let words = line.split(separator: " ").map(String.init)
                    .filter { $0 != "@_exported" && $0 != "@testable" }
                if words.first == "import", let module = words.dropFirst().first, Self.forbidden.contains(module) {
                    offences.append("\(file.lastPathComponent): \(line)")
                }
            }
        }
        #expect(offences.isEmpty)
    }
}
