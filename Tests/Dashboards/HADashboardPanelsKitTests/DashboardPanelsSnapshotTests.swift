#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// Draws every page on the fixture host, once it has read what it shows, in light and dark, at
/// an iPhone 17 Pro's size (the whole of a long settings page, at its width).
///
/// References were recorded on an iPhone 17 simulator running iOS 27.2, the one CI pins in
/// `fastlane/lanes/testing.rb`. Other devices and OS versions draw text and bars slightly differently, so
/// re-record on that pair. To record, set
/// `SNAPSHOT_TESTING_RECORD=all` in the test scheme's environment (or pass `record: .all` below),
/// run the tests once, and run them again without it to confirm the new references.
///
/// One at a time: each page is drawn in a window of its own while it reads the host.
@Suite(.serialized)
@MainActor
struct DashboardPanelsSnapshotTests {
    /// The same image, drawn on the same simulator, comes back identical; a little room is left
    /// for anti-aliasing.
    static let precision: Float = 0.99
    static let perceptualPrecision: Float = 0.98

    init() {
        OfflineURLProtocol.install
        // The pages read the fixture server's zone; what reads the device's (the system's month
        // view, "today") reads the same one.
        NSTimeZone.default = TimeZone(identifier: DashboardPanelsPreviewFixtures.timeZone) ?? .gmt
        // Drawn in the default colours, whatever palette another test or a host app left behind.
        HAThemeStore.current = nil
    }

    @Test(arguments: DashboardPanelsSnapshotPage.allCases)
    func page(_ page: DashboardPanelsSnapshotPage) async {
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
