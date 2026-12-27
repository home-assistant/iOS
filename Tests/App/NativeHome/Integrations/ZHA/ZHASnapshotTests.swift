#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// Draws every page of the Zigbee panel on the fixture host, in light and dark. Recorded as the
/// other pages are: on an iPhone 17 simulator running iOS 27.2.
@Suite(.serialized, .sharedState)
@MainActor
struct ZHASnapshotTests {
    init() {
        IntegrationsSnapshot.setUp()
    }

    @Test(arguments: ZHASnapshotPage.allCases)
    func page(_ page: ZHASnapshotPage) async {
        await IntegrationsSnapshot.assert(
            page.view(),
            suite: "ZHASnapshotTests",
            named: page.rawValue,
            size: page.size,
            // The sheets' bars move into place after the page has loaded.
            settle: 1
        )
    }
}
#endif
