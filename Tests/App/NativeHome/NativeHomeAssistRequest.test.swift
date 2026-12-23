@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// A link that opens Assist on another server talks to that server, not the one whose pages are
/// shown.
@MainActor
@Suite(.sharedState)
struct NativeHomeAssistRequestTests {
    @Test func assistTalksToTheServerTheLinkNames() {
        let servers = FakeServerManager(initial: 2)
        Current.servers = servers
        let shown = servers.all[0]
        let named = servers.all[1]

        #expect(NativeHomeAssistRequest(serverIdentifier: named.identifier).server(shown: shown) === named)
        #expect(NativeHomeAssistRequest().server(shown: shown) === shown)
        // A server that was removed since leaves the one shown.
        #expect(NativeHomeAssistRequest(serverIdentifier: .init(rawValue: "gone")).server(shown: shown) === shown)
    }

    @Test func aLinkOnAnotherServerOpensAssistForIt() {
        let servers = FakeServerManager(initial: 2)
        Current.servers = servers
        let viewModel = NativeHomeViewModel(server: servers.all[0])

        viewModel.showAssist(pipelineId: "p", startsListening: true, server: servers.all[1])

        #expect(viewModel.router.assist?.serverIdentifier == servers.all[1].identifier)
        #expect(viewModel.router.assist?.pipelineId == "p")
        #expect(viewModel.router.assist?.startsListening == true)
    }
}
