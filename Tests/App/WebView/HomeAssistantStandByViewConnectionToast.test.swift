@testable import HomeAssistant
import Shared
import Testing

struct HomeAssistantStandByViewConnectionToastTests {
    @MainActor @Test func remoteUIToastNamesHomeAssistantLink() {
        let server = HomeAssistantStandByView.previewServer(
            name: "Link Server",
            configuredURLTypes: [.remoteUI],
            activeURLType: .remoteUI
        )
        let view = HomeAssistantStandByView(server: server, emptyState: nil)

        #expect(view.connectionTypeToastMessage == "Using Home Assistant Link Remote UI URL.")
    }

    @MainActor @Test(arguments: [
        (ConnectionInfo.URLType.internal, L10n.Connection.ActiveUrlType.Toast.internal),
        (.external, L10n.Connection.ActiveUrlType.Toast.external),
    ])
    func eachConnectionTypeExplainsItself(activeURLType: ConnectionInfo.URLType, message: String) {
        let server = HomeAssistantStandByView.previewServer(
            name: "Home",
            configuredURLTypes: [.internal, .external],
            activeURLType: activeURLType
        )
        let view = HomeAssistantStandByView(server: server, emptyState: nil)

        #expect(view.connectionTypeToastMessage == message)
    }
}
