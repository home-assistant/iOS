import Foundation
import HADashboardUIKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// With the App Labs native home on, the settings list Home Assistant's own pages first, the ones
/// the app draws as links and the others said to have no native version, with the app's own
/// settings behind a row; a search finds both.
///
/// `.sharedState`: the native home's server is installed in the shared `Current`.
@MainActor
@Suite(.sharedState)
struct SettingsViewHomeAssistantPagesTests {
    @Test func homeAssistantsPagesComeFirstWithTheAppsBehindARow() async throws {
        let (driver, viewModel, coordinator) = await show()
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains { $0.contains(ConfigDashboardPage.areas.title) })
        #expect(labels.contains { $0.contains(L10n.NativeHome.Settings.Companion.title) })
        #expect(viewModel.router.isCoveredBySettings)

        // A page the app draws is pushed.
        let root = driver.depth
        await #expect(driver.tapButton(titled: ConfigDashboardPage.areas.title))
        let pushed = await driver.waitUntil { driver.depth > root }
        #expect(pushed)
        await driver.popToRoot()

        // The app's own settings are behind their row.
        let companion = try await #require(driver.accessibilityLabels().first {
            $0.contains(L10n.NativeHome.Settings.Companion.title)
        })
        await #expect(driver.tapButton(titled: companion))
        let pushedTheApps = await driver.waitUntil { driver.depth > root }
        #expect(pushedTheApps)
        withExtendedLifetime(coordinator) {}
    }

    @Test func aPageTheAppDoesNotDrawIsSaid() async throws {
        let (driver, _, coordinator) = await show()
        defer { withExtendedLifetime(coordinator) {} }
        defer { driver.close() }

        await #expect(driver.tapButton(titled: ConfigDashboardPage.cloud.title))

        let said = await driver.waitUntil { driver.alert != nil }
        #expect(said)
        #expect(driver.alert?.message == L10n.NativeHome.Unsupported.feature(ConfigDashboardPage.cloud.title))
        await driver.tapAlertButton(L10n.okLabel)
    }

    @Test func aSearchFindsHomeAssistantsPagesByWhatTheyAreAbout() async throws {
        let (driver, _, coordinator) = await show()
        defer { withExtendedLifetime(coordinator) {} }
        defer { driver.close() }

        await driver.search(ConfigDashboardPage.areas.summary)

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains { $0.contains(L10n.NativeHome.Settings.HomeAssistant.header) })
        #expect(labels.contains { $0.contains(ConfigDashboardPage.areas.title) })
    }

    @Test func theSettingsStandTheNativeHomeDownWhileTheyAreUp() async throws {
        let (driver, viewModel, coordinator) = await show()
        defer { withExtendedLifetime(coordinator) {} }
        #expect(viewModel.router.isCoveredBySettings)

        driver.close()
        let uncovered = await driver.waitUntil { !viewModel.router.isCoveredBySettings }

        #expect(uncovered)
        #expect(viewModel.isAdmin)
    }

    /// The settings over a native home whose server has answered, as an administrator.
    private func show() async -> (SwiftUIScreenDriver, NativeHomeViewModel, MockAppCoordinator) {
        let viewModel = await NativeHomeStubServer.install(
            reply: NativeHomeStubServer.homeReply(components: ["conversation", "energy", "cloud", "zone"])
        ).loadedViewModel()
        let coordinator = MockAppCoordinator()
        coordinator.frontend = NativeHomeFrontend(viewModel: viewModel, showRoot: {})
        let presenter = AppSettingsPresenter()
        presenter.appCoordinator = coordinator
        let driver = await SwiftUIScreenDriver.show(
            SettingsView(
                recentAlerts: RecentServerAlertsObserver(fetch: { [] }),
                nativeHome: NativeHomeState(isEnabled: true)
            )
            .environment(\.appSettingsPresenter, presenter)
            .injectingViewControllerProvider(),
            size: CGSize(width: 390, height: 1400),
            inNavigationStack: false
        )
        return (driver, viewModel, coordinator)
    }
}
