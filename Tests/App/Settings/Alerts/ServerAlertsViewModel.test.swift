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

        #expect(viewModel.alerts == alerts)
        #expect(!viewModel.isLoading)
        #expect(!viewModel.failedToLoad)
    }

    @Test func aFailedLoadSaysSo() async {
        let viewModel = ServerAlertsViewModel(fetch: { throw TestError.offline })

        await viewModel.load()

        #expect(viewModel.alerts.isEmpty)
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
        #expect(viewModel.alerts == alerts)
    }
}
