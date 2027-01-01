#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI
import Testing

/// Draws each page and editor of the registries on the fixture host once it has read what it
/// shows, in light and dark. Recorded as the other pages are: on an iPhone 17 running iOS 27.2.
@Suite(.serialized)
@MainActor
struct RegistriesSnapshotTests {
    init() {
        RegistriesSnapshot.prepare()
    }

    @Test(arguments: RegistriesSnapshotPage.allCases)
    func page(_ page: RegistriesSnapshotPage) async {
        await RegistriesSnapshot.assert(
            page.view(),
            suite: "RegistriesSnapshotTests",
            named: page.rawValue,
            size: page.size
        )
    }
}
#endif
