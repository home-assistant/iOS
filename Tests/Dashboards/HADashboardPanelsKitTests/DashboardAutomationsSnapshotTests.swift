#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// Draws the automation, script and scene editors on the fixture host, once each has read what it
/// shows, in light and dark. Recorded as ``DashboardPanelsSnapshotTests`` says: an iPhone 17
/// simulator running iOS 27.2.
@Suite(.serialized)
@MainActor
struct DashboardAutomationsSnapshotTests {
    init() {
        OfflineURLProtocol.install
        NSTimeZone.default = TimeZone(identifier: DashboardPanelsPreviewFixtures.timeZone) ?? .gmt
        HAThemeStore.current = nil
    }

    @Test(arguments: DashboardAutomationsSnapshotPage.allCases)
    func page(_ page: DashboardAutomationsSnapshotPage) async {
        await assertSnapshots(of: page, editorStyle: .homeAssistant)
    }

    @Test(arguments: DashboardAutomationsSnapshotPage.platformPages)
    func platformPage(_ page: DashboardAutomationsSnapshotPage) async {
        await assertSnapshots(of: page, editorStyle: .platform)
    }

    private func assertSnapshots(
        of page: DashboardAutomationsSnapshotPage,
        editorStyle: DashboardAutomationEditorStyle,
        testName: String = #function
    ) async {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let image = await PanelSnapshotRenderer.image(
                of: page.view()
                    .environment(\.dashboardAutomationEditorStyle, editorStyle)
                    .environment(\.locale, Locale(identifier: "en_US"))
                    .offlineImages(),
                style: style,
                size: page.size
            )
            assertSnapshot(
                of: image,
                as: .image(
                    precision: DashboardPanelsSnapshotTests.precision,
                    perceptualPrecision: DashboardPanelsSnapshotTests.perceptualPrecision,
                    scale: PanelSnapshotRenderer.scale
                ),
                named: "\(page.rawValue)-\(style == .light ? "light" : "dark")",
                testName: testName
            )
        }
    }
}
#endif
