#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SnapshotTesting
import SwiftUI
import Testing

/// Draws the forms with the system's components, in light and dark: fields that are white rows on the
/// gray page of an inset grouped list. Recorded as the other pages are: on an iPhone 17 running
/// iOS 27.2.
@Suite(.serialized)
@MainActor
struct PlatformFormsSnapshotTests {
    init() {
        RegistriesSnapshot.prepare()
    }

    @Test(arguments: PlatformFormSnapshotPage.allCases)
    func form(_ page: PlatformFormSnapshotPage) async {
        await RegistriesSnapshot.assert(
            page.view().withoutBottomFade(),
            suite: "PlatformFormsSnapshotTests",
            named: page.rawValue,
            size: page.size
        )
    }

    /// The card editor lays its page out by hand, with the card over its fields.
    @Test func cardEditor() async {
        let page = DashboardCardDialogSnapshotPage.tile
        await RegistriesSnapshot.assert(
            page.view().haComponentStyle(.platform).withoutBottomFade(),
            suite: "PlatformFormsSnapshotTests",
            named: "cardEditor",
            size: page.size
        )
    }
}

private extension View {
    /// The system fades a list out behind the button at the bottom. In dark mode it draws that fade on some
    /// runs and not on others, which would fail pictures of forms that did not change.
    @ViewBuilder
    func withoutBottomFade() -> some View {
        if #available(iOS 26.0, *) {
            scrollEdgeEffectHidden(true, for: .bottom)
        } else {
            self
        }
    }
}
#endif
