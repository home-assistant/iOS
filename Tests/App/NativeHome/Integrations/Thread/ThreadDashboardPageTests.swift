#if os(iOS)
import HADashboardPanelsKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// What the Thread page asks before it changes a network, and what it tells the server.
@Suite(.sharedState)
@MainActor
struct ThreadDashboardPageTests {
    private func open() async -> IntegrationPageDriver {
        let page = IntegrationPageDriver { host in NavigationStack { ThreadDashboardPage(host: host) } }
        await #expect(page.says("MyHome"))
        return page
    }

    private func isAsked(_ page: IntegrationPageDriver, _ isIt: (ThreadServerRequest) -> Bool) async -> Bool {
        await page.screen.waitUntil(timeout: 20) {
            page.requests.contains {
                if case let .thread(request) = $0 {
                    return isIt(request)
                }
                return false
            }
        }
    }

    @Test func aChannelThatDoesNotExistIsNotSetAndOneThatDoesIs() async {
        let page = await open()
        defer { page.screen.close() }
        await #expect(page.says("Home Assistant"))
        await #expect(page.choose("Change channel"))
        await #expect(page.asks("Change channel"))
        await page.answer("99", with: "Change channel")
        await #expect(page.asks("Invalid channel"))
        await page.answer(with: "OK")
        await #expect(page.choose("Change channel"))
        await #expect(page.asks("Change channel"))
        await page.answer("20", with: "Change channel")
        await #expect(isAsked(page) {
            if case .otbrSetChannel(_, 20) = $0 { true } else { false }
        })
        await #expect(page.asks("Channel change in progress"))
        #expect(page.screen.alert?.message?.contains("5") == true)
    }

    @Test func aBorderRouterIsOnlyResetOnceThatIsConfirmed() async {
        let page = await open()
        defer { page.screen.close() }
        await #expect(page.says("Home Assistant"))
        await #expect(page.choose("Reset border router"))
        await #expect(page.asks("Reset border router?"))
        #expect(!page.requests.contains {
            if case .thread(.otbrCreateNetwork) = $0 { true } else { false }
        })
        page.host.integrationsServer.refusal = DashboardPanelError(message: "Busy")
        await page.answer(with: "OK")
        await #expect(isAsked(page) {
            if case .otbrCreateNetwork = $0 { true } else { false }
        })
        // What the server says when it does not do it.
        await #expect(page.asks("Failed to configure the border router"))
        #expect(page.screen.alert?.message == "Busy")
    }

    @Test func anotherNetworkBecomesThePreferredOne() async {
        let page = await open()
        defer { page.screen.close() }
        await #expect(page.tap("Make preferred network"))
        await #expect(page.isAsked(.thread(.setPreferredDataset(datasetId: "01THREADOLD"))))
    }

    @Test func aNetworkNoBorderRouterIsOnCanBeDeleted() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.thread.routerMessages = []
        let page = IntegrationPageDriver(host: host) { host in NavigationStack { ThreadDashboardPage(host: host) } }
        defer { page.screen.close() }
        await #expect(page.tap("Delete Thread network credentials"))
        await #expect(page.screen.waitUntil { page.screen.alert?.title?.hasPrefix("Delete ") == true })
        await page.answer(with: "Delete")
        await #expect(isAsked(page) {
            if case .deleteDataset = $0 { true } else { false }
        })
    }
}
#endif
