#if os(iOS) && !targetEnvironment(macCatalyst)
@testable import HomeAssistant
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
}
#endif
