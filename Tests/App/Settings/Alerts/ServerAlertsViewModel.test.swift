import Foundation
@testable import HomeAssistant
@testable import Shared
import Testing

@MainActor
struct ServerAlertsViewModelTests {
    private enum TestError: Error {
        case offline
    }

    @Test func loadingListsTheAlerts() async {
        let alerts = [ServerAlert.sample(id: "a"), ServerAlert.sample(id: "b")]
        let viewModel = ServerAlertsViewModel(fetch: { alerts })
        #expect(viewModel.isLoading)

        await viewModel.load()

        #expect(viewModel.items.map(\.alert) == alerts)
        #expect(!viewModel.isLoading)
        #expect(!viewModel.failedToLoad)
    }

    @Test func aFailedLoadSaysSo() async {
        let viewModel = ServerAlertsViewModel(fetch: { throw TestError.offline })

        await viewModel.load()

        #expect(viewModel.items.isEmpty)
        #expect(!viewModel.isLoading)
        #expect(viewModel.failedToLoad)
    }

    /// A later successful load clears the failure.
    @Test func reloadingAfterAFailureRecovers() async {
        var shouldFail = true
        let alerts = [ServerAlert.sample(id: "a")]
        let viewModel = ServerAlertsViewModel(fetch: {
            if shouldFail { throw TestError.offline }
            return alerts
        })

        await viewModel.load()
        #expect(viewModel.failedToLoad)

        shouldFail = false
        await viewModel.load()
        #expect(!viewModel.failedToLoad)
        #expect(viewModel.items.map(\.alert) == alerts)
    }

    /// An alert naming versions is listed when they cover one of the servers, badged with its name, or
    /// this app; one naming no versions at all concerns everyone.
    @Test func onlyAlertsThatConcernTheUserAreListed() async {
        let servers = FakeServerManager()
        let home = servers.add(identifier: "home", serverInfo: with(ServerInfo.fake()) {
            $0.remoteName = "Home"
            $0.version = Version(major: 2026, minor: 12, patch: 0)
        })
        let cabin = servers.add(identifier: "cabin", serverInfo: with(ServerInfo.fake()) {
            $0.remoteName = "Cabin"
            $0.version = Version(major: 2026, minor: 12, patch: 2)
        })

        func alert(_ id: String, _ edit: (inout ServerAlert) -> Void) -> ServerAlert {
            var alert = ServerAlert.sample(id: id)
            edit(&alert)
            return alert
        }
        let alerts = [
            alert("old-core") { $0.core = .init(min: nil, max: Version(major: 2026, minor: 12, patch: 1)) },
            alert("every-core") { $0.core = .init(min: Version(major: 2020), max: nil) },
            alert("android") { $0.android = .init(min: nil, max: Version(major: 2026)) },
            alert("ancient-core") { $0.core = .init(min: nil, max: Version(major: 2020)) },
            alert("this-app") { $0.ios = .init(min: nil, max: Version(major: 2026, minor: 12)) },
            alert("everyone") { _ in },
        ]
        let viewModel = ServerAlertsViewModel(
            fetch: { alerts },
            servers: { [home, cabin] },
            appVersion: { Version(major: 2026, minor: 11) }
        )

        await viewModel.load()

        #expect(viewModel.items.map(\.id) == ["old-core", "every-core", "this-app", "everyone"])
        #expect(viewModel.items.map(\.affectedServerNames) == [["Home"], ["Home", "Cabin"], [], []])
    }
}
