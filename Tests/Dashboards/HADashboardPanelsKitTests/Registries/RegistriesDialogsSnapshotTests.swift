#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI
import Testing

/// Draws the device, integration, application credentials, helper and entity pages of the
/// registries' slice on the fixture host, in light and dark. Recorded as the other pages are: on
/// an iPhone 17 running iOS 27.2.
@Suite(.serialized)
@MainActor
struct RegistriesDialogsSnapshotTests {
    init() {
        RegistriesSnapshot.prepare()
    }

    @Test(arguments: RegistriesDialogsSnapshotPage.allCases)
    func page(_ page: RegistriesDialogsSnapshotPage) async {
        await RegistriesSnapshot.assert(
            page.view(),
            suite: "RegistriesDialogsSnapshotTests",
            named: page.rawValue,
            size: page.size
        )
    }
}
#endif
