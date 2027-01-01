#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// Draws the core's settings pages of the system pages' folder on the fixture host, once each has
/// read what it shows, in light and dark. Recorded as the other pages are: on an iPhone 17
/// running iOS 27.2.
@Suite(.serialized)
@MainActor
struct SystemPagesCoreSnapshotTests {
    init() {
        OfflineURLProtocol.install
        NSTimeZone.default = TimeZone(identifier: DashboardPanelsPreviewFixtures.timeZone) ?? .gmt
        HAThemeStore.current = nil
    }

    @Test(arguments: SystemPagesCoreSnapshotPage.allCases)
    func page(_ page: SystemPagesCoreSnapshotPage) async {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let image = await PanelSnapshotRenderer.image(
                of: page.view()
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
                named: "\(page.rawValue)-\(style == .light ? "light" : "dark")"
            )
        }
    }
}
#endif
