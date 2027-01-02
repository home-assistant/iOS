@testable import HomeAssistant
@testable import Shared
import Testing
import UIKit

/// The invitation link a server's settings screen shares.
@MainActor
struct ConnectionSettingsViewModelInvitationTests {
    @Test func invitesToTheServersExternalAddress() throws {
        let server = Server.fake()
        let viewModel = ConnectionSettingsViewModel(server: server)

        let url = try #require(viewModel.invitationURL())

        let address = try #require(server.info.connection.invitationURL())
        #expect(url.absoluteString == "https://my.home-assistant.io/invite/#url=\(address.absoluteString)")
    }

    @Test func offersNoInvitationWithoutAnAddress() {
        let server = Server.fake { info in
            info.connection.set(address: nil, for: .external)
            info.connection.set(address: nil, for: .internal)
        }
        let viewModel = ConnectionSettingsViewModel(server: server)

        #expect(viewModel.invitationURL() == nil)
    }
}
