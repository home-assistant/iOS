@testable import HomeAssistant
import SFSafeSymbols
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Using the stand-by screen: the settings and clean-cache buttons that turn up while loading takes
/// too long, coming back to the foreground restarting that wait, the server pill and the connection
/// type indicator.
///
/// `.sharedState`: the pill reads `Current.servers`, and the indicator shows the app-wide toast.
@Suite(.sharedState)
@MainActor
struct HomeAssistantStandByViewInteractionTests {
    private func withServers(_ count: Int, _ body: () async throws -> Void) async rethrows {
        let previousServers = Current.servers
        Current.servers = FakeServerManager.loopback(count)
        defer { Current.servers = previousServers }
        try await body()
    }

    private func server(activeURLType: ConnectionInfo.URLType = .internal) -> Server {
        HomeAssistantStandByView.previewServer(
            name: "Home",
            configuredURLTypes: [.internal, .external],
            activeURLType: activeURLType
        )
    }

    @Test func aSlowLoadOffersSettingsAndACleanReload() async {
        await withServers(1) {
            let presenter = AppSettingsPresenter()
            var cleanReloads = 0
            let driver = await SwiftUIScreenDriver.show(
                HomeAssistantStandByView(
                    server: server(),
                    emptyState: nil,
                    onCleanCacheAndReload: { cleanReloads += 1 },
                    delayedSettingsButtonDelay: .zero,
                    cleanCacheButtonDelay: .zero,
                    contentFadeAnimation: nil
                )
                .environment(\.appSettingsPresenter, presenter),
                size: CGSize(width: 390, height: 844),
                inNavigationStack: false
            )
            defer { driver.close() }

            let labels = await driver.accessibilityLabels()
            #expect(labels.contains(L10n.WebView.EmptyState.cleanCacheAndReloadButton))

            let tappedSettings = await driver.tapButton(titled: L10n.WebView.EmptyState.openSettingsButton)
            #expect(tappedSettings)
            #expect(presenter.isSheetPresented)

            let tappedClean = await driver.tapButton(titled: L10n.WebView.EmptyState.cleanCacheAndReloadButton)
            #expect(tappedClean)
            #expect(cleanReloads == 1)

            // Coming back to the app restarts the wait, so the buttons come back with it.
            NotificationCenter.default.post(name: UIApplication.willEnterForegroundNotification, object: nil)
            await driver.settle()
            let labelsAgain = await driver.accessibilityLabels()
            #expect(labelsAgain.contains(L10n.WebView.EmptyState.cleanCacheAndReloadButton))
        }
    }

    @Test func theServerPillOpensTheServerPicker() async {
        await withServers(2) {
            var selections = 0
            let driver = await SwiftUIScreenDriver.show(
                HomeAssistantStandByView(
                    server: server(),
                    emptyState: nil,
                    onSelectServerTapped: { selections += 1 },
                    contentFadeAnimation: nil
                ),
                size: CGSize(width: 390, height: 844),
                inNavigationStack: false
            )
            defer { driver.close() }
            await driver.settle()

            let tapped = await driver.tapButton(titled: "Home")

            #expect(tapped)
            #expect(selections == 1)
        }
    }

    @Test func theConnectionIndicatorExplainsTheConnectionInAToast() async {
        await withServers(2) {
            let driver = await SwiftUIScreenDriver.show(
                HomeAssistantStandByView(server: server(activeURLType: .external), emptyState: nil),
                size: CGSize(width: 390, height: 844),
                inNavigationStack: false
            )
            defer { driver.close() }
            // A network change is picked up for the indicator's icon.
            NotificationCenter.default.post(
                name: Current.connectivity.connectivityDidChangeNotification(),
                object: nil
            )
            await driver.settle()

            let tapped = await driver.tapButton(titled: L10n.Connection.ActiveUrlType.Toast.title)

            #expect(tapped)
            if #available(iOS 18, *) {
                #expect(ToastPresenter.shared.toast?.message == L10n.Connection.ActiveUrlType.Toast.external)
                ToastPresenter.shared.hide(id: ToastPresenter.shared.toast?.id ?? "")
            }
        }
    }

    @Test(arguments: [true, false])
    func theIndicatorShowsHowTheHomeNetworkIsReached(wired: Bool) async {
        let networkType: NetworkType = wired ? .ethernet : .cellular
        let symbol: SFSymbol = wired ? .cableConnector : .houseFill
        let previousNetworkType = Current.connectivity.simpleNetworkType
        Current.connectivity.simpleNetworkType = { networkType }
        defer { Current.connectivity.simpleNetworkType = previousNetworkType }
        await withServers(2) {
            let driver = await SwiftUIScreenDriver.show(
                HomeAssistantStandByView(server: server(activeURLType: .internal), emptyState: nil),
                size: CGSize(width: 390, height: 844),
                inNavigationStack: false
            )
            defer { driver.close() }

            let tapped = await driver.tapButton(titled: L10n.Connection.ActiveUrlType.Toast.title)

            #expect(tapped)
            if #available(iOS 18, *) {
                #expect(ToastPresenter.shared.toast?.symbol == symbol)
                #expect(ToastPresenter.shared.toast?.message == L10n.Connection.ActiveUrlType.Toast.internal)
                ToastPresenter.shared.hide(id: ToastPresenter.shared.toast?.id ?? "")
            }
        }
    }
}
