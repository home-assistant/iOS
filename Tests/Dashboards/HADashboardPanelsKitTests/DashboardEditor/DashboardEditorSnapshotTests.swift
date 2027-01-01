#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// Draws the dashboard editor on the fixture host, once it has read what it
/// shows, in light and dark. Recorded as the other pages are: on an iPhone 17 running iOS 27.2.
@Suite(.serialized)
@MainActor
struct DashboardEditorSnapshotTests {
    init() {
        OfflineURLProtocol.install
        HAThemeStore.current = nil
    }

    @Test(arguments: DashboardEditorSnapshotPage.allCases)
    func page(_ page: DashboardEditorSnapshotPage) async {
        await assertDrawn(page.rawValue, size: page.size) { await page.view() }
    }

    @Test(arguments: DashboardCardDialogSnapshotPage.allCases)
    func card(_ page: DashboardCardDialogSnapshotPage) async {
        await assertDrawn(page.rawValue, size: page.size) { await page.view() }
    }

    @Test(arguments: DashboardViewDialogSnapshotPage.allCases)
    func view(_ page: DashboardViewDialogSnapshotPage) async {
        await assertDrawn(page.rawValue, size: page.size) { await page.view() }
    }

    private func assertDrawn(
        _ name: String,
        size: CGSize,
        testName: String = #function,
        view: () async -> AnyView
    ) async {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let image = await PanelSnapshotRenderer.image(
                of: view()
                    .environment(\.locale, Locale(identifier: "en_US"))
                    .offlineImages(),
                style: style,
                size: size
            )
            assertSnapshot(
                of: image,
                as: .image(
                    precision: DashboardPanelsSnapshotTests.precision,
                    perceptualPrecision: DashboardPanelsSnapshotTests.perceptualPrecision,
                    scale: PanelSnapshotRenderer.scale
                ),
                named: "\(name)-\(style == .light ? "light" : "dark")",
                testName: testName
            )
        }
    }
}
#endif
