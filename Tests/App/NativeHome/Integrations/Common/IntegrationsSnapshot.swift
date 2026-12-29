import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// Draws a page of the integrations' panels on the fixture host, once it has read what it shows,
/// in light and dark, and sets it against its references.
///
/// The references are in `Integrations/__Snapshots__`, under the name of the suite that draws them; one
/// that is missing is written, and the test fails once to say so.
@MainActor
enum IntegrationsSnapshot {
    /// Call from a suite's `init`.
    static func setUp() {
        HAThemeStore.current = nil
    }

    /// `Tests/App/NativeHome/Integrations/__Snapshots__/<suite>`.
    static func directory(suite: String, file: StaticString = #filePath) -> String {
        var url = URL(fileURLWithPath: "\(file)")
        while url.lastPathComponent != "Integrations", url.pathComponents.count > 1 {
            url.deleteLastPathComponent()
        }
        return url.appendingPathComponent("__Snapshots__").appendingPathComponent(suite).path
    }

    /// - Parameters:
    ///   - view: the page, in the stack it is shown in.
    ///   - suite: the folder of the references: the suite's name.
    ///   - name: the page's name in the references' file names.
    ///   - settle: how long the page is given, beyond its spinners, before it is drawn: what a
    ///     subscription sends comes in after the page has loaded, and later still on a busy
    ///     machine.
    static func assert(
        _ view: some View,
        suite: String,
        named name: String,
        size: CGSize = PanelSnapshotRenderer.phone,
        settle: TimeInterval = 0.3,
        fileID: StaticString = #fileID,
        file: StaticString = #filePath,
        line: UInt = #line,
        column: UInt = #column
    ) async {
        let timeZone = NSTimeZone.default
        NSTimeZone.default = TimeZone(identifier: DashboardPanelsPreviewFixtures.timeZone) ?? .gmt
        defer { NSTimeZone.default = timeZone }
        for style in [UIUserInterfaceStyle.light, .dark] {
            let image = await PanelSnapshotRenderer.image(
                of: IntegrationsSnapshotSettle(seconds: settle) { view }
                    .environment(\.locale, Locale(identifier: "en_US"))
                    .environment(\.dashboardPanelNow, DashboardSystemPreviewServer.now)
                    .offlineImages(),
                style: style,
                size: size
            )
            let failure = verifySnapshot(
                of: image,
                as: .image(
                    precision: 0.99,
                    perceptualPrecision: 0.98,
                    scale: PanelSnapshotRenderer.scale
                ),
                named: "\(name)-\(style == .light ? "light" : "dark")",
                snapshotDirectory: directory(suite: suite, file: file),
                fileID: fileID,
                file: file,
                // The pictures of every suite are in one bundle, so their names tell the suites apart.
                testName: suite,
                line: line,
                column: column
            )
            if let failure {
                Issue.record(
                    Comment(rawValue: failure),
                    sourceLocation: SourceLocation(
                        fileID: "\(fileID)",
                        filePath: "\(file)",
                        line: Int(line),
                        column: Int(column)
                    )
                )
            }
        }
    }
}

/// Keeps the renderer waiting for a moment: it draws once no spinner turns, so a spinner too faint
/// to see turns over the page until the time is up.
private struct IntegrationsSnapshotSettle<Content: View>: View {
    let seconds: TimeInterval
    @ViewBuilder let content: Content
    @State private var isSettled = false

    var body: some View {
        content
            .overlay {
                if !isSettled, seconds > 0 {
                    ProgressView()
                        .opacity(0.02)
                }
            }
            .task {
                try? await Task.sleep(for: .seconds(seconds))
                isSettled = true
            }
    }
}
