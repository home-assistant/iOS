#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// Draws a page of the registries' slice once it has read what it shows, in light and dark, and
/// compares each with its reference. The references are kept with the other pages', in the
/// tests' `__Snapshots__/Registries/<suite>` folder, recorded on an iPhone 17 running iOS 27.2.
@MainActor
enum RegistriesSnapshot {
    /// `…/Tests/HADashboardPanelsKitTests/__Snapshots__/Registries`.
    private static let directory = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appendingPathComponent("__Snapshots__/Registries")

    /// What every suite does before it draws: nothing reaches the network, and the pages are
    /// drawn in the default colours.
    static func prepare() {
        OfflineURLProtocol.install
        HAThemeStore.current = nil
    }

    /// - Parameters:
    ///   - suite: The folder the references are kept in, as the suite is called.
    ///   - name: What the page is called in its reference's name.
    static func assert(
        _ view: some View,
        suite: String,
        named name: String,
        size: CGSize = PanelSnapshotRenderer.phone,
        fileID: StaticString = #fileID,
        filePath: StaticString = #filePath,
        line: UInt = #line,
        column: UInt = #column
    ) async {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let image = await PanelSnapshotRenderer.image(
                of: view
                    .environment(\.locale, Locale(identifier: "en_US"))
                    .offlineImages(),
                style: style,
                size: size
            )
            let failure = verifySnapshot(
                of: image,
                as: .image(
                    precision: DashboardPanelsSnapshotTests.precision,
                    perceptualPrecision: DashboardPanelsSnapshotTests.perceptualPrecision,
                    scale: PanelSnapshotRenderer.scale
                ),
                named: "\(name)-\(style == .light ? "light" : "dark")",
                snapshotDirectory: directory.appendingPathComponent(suite).path,
                file: filePath,
                testName: "page",
                line: line
            )
            if let failure {
                Issue.record(
                    Comment(rawValue: failure),
                    sourceLocation: SourceLocation(
                        fileID: "\(fileID)",
                        filePath: "\(filePath)",
                        line: Int(line),
                        column: Int(column)
                    )
                )
            }
        }
    }
}
#endif
