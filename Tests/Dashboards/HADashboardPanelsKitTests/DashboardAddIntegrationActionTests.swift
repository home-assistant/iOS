@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI
import Testing

/// The settings' pages open the host's "Add integration" page on what they are about.
@MainActor
struct DashboardAddIntegrationActionTests {
    @Test func theHostsPageIsToldWhatItOpensOnAndHowItIsShown() {
        var asked: [(start: DashboardAddIntegrationStart, isPushed: Bool)] = []
        var hasFinished = false
        let action = DashboardAddIntegrationAction { start, isPushed, onFinish in
            asked.append((start, isPushed))
            onFinish(nil)
            return AnyView(EmptyView())
        }

        _ = action()
        _ = action(.domain("hue"), isPushed: true) { _ in hasFinished = true }

        #expect(asked.map(\.start) == [.all, .domain("hue")])
        #expect(asked.map(\.isPushed) == [false, true])
        #expect(hasFinished)
    }

    @Test(arguments: [
        (RegistriesRoute.addIntegration(domain: nil, brand: nil), DashboardAddIntegrationStart.all),
        (.addIntegration(domain: "hue", brand: nil), .domain("hue")),
        (.addIntegration(domain: nil, brand: "google"), .brand("google")),
    ])
    func anAddressOpensTheHostsPage(route: RegistriesRoute, start: DashboardAddIntegrationStart) async {
        var opened: Set<DashboardAddIntegrationStart> = []
        let host = DashboardRegistriesPreviewHost()
        _ = await PanelSnapshotRenderer.image(
            of: NavigationStack { RegistriesRouteView(route: route, host: host) }
                .environmentObject(host.context)
                .environment(\.dashboardAddIntegration, DashboardAddIntegrationAction { start, _, _ in
                    opened.insert(start)
                    return AnyView(EmptyView())
                }),
            style: .light
        )
        #expect(opened == [start])
    }
}
