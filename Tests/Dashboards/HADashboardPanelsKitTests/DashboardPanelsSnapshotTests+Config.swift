#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

extension DashboardPanelsSnapshotTests {
    /// The settings' pages about the home's registries, in light and dark.
    @Test(arguments: DashboardConfigSnapshotPage.allCases)
    func configPage(_ page: DashboardConfigSnapshotPage) async {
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
                    precision: Self.precision,
                    perceptualPrecision: Self.perceptualPrecision,
                    scale: PanelSnapshotRenderer.scale
                ),
                named: "\(page.rawValue)-\(style == .light ? "light" : "dark")"
            )
        }
    }
}
#endif
