#if os(iOS) && !targetEnvironment(macCatalyst)
@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing

struct LiveActivityPayloadReferenceViewTests {
    @available(iOS 17.2, *)
    @MainActor
    @Test func payloadReferenceList() {
        assertLightDarkSnapshots(
            of: NavigationStack { LiveActivityPayloadReferenceView() },
            drawHierarchyInKeyWindow: true
        )
    }

    @available(iOS 17.2, *)
    @MainActor
    @Test func payloadReferenceWhenField() {
        assertLightDarkSnapshots(
            of: NavigationStack { LiveActivityPayloadFieldView(field: .when) },
            drawHierarchyInKeyWindow: true
        )
    }

    @available(iOS 17.2, *)
    @Test func settingsSearchFindsThePayloadReference() {
        let titles = LiveActivitySettingsView.settingsSearchEntries.map(\.title)
        #expect(titles.contains(L10n.LiveActivity.Reference.title))
    }
}
#endif
