#if os(iOS)
import Foundation
@testable import HomeAssistant
import SharedTesting
import Testing

/// Draws "Add integration" on the fixture host, in light and dark. Recorded as the other pages are:
/// on an iPhone 17 simulator running iOS 27.2.
@Suite(.serialized, .sharedState)
@MainActor
struct AddIntegrationSnapshotTests {
    init() {
        IntegrationsSnapshot.setUp()
    }

    @Test(arguments: AddIntegrationSnapshotPage.allCases)
    func page(_ page: AddIntegrationSnapshotPage) async {
        await IntegrationsSnapshot.assert(page.view(), suite: "AddIntegrationSnapshotTests", named: page.rawValue)
    }
}
#endif
