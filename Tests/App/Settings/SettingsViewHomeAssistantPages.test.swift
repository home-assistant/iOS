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
        #expect(labels.contains { $0.contains(FrontendStrings.uiPanelConfigDashboardCompanionMain) })
        #expect(viewModel.router.isCoveredBySettings)

        // A page the app draws is pushed.
        let root = driver.depth
        await #expect(driver.tapButton(titled: ConfigDashboardPage.areas.title))
        let pushed = await driver.waitUntil { driver.depth > root }
        #expect(pushed)
        await driver.popToRoot()

        // The app's own settings are behind their row.
        let companion = try await #require(driver.accessibilityLabels().first {
            $0.contains(FrontendStrings.uiPanelConfigDashboardCompanionMain)
        })
        await #expect(driver.tapButton(titled: companion))
        let pushedTheApps = await driver.waitUntil { driver.depth > root }
        #expect(pushedTheApps)
        withExtendedLifetime(coordinator) {}
    }

    /// A screen opened from the app's own settings lands on top of them, and going back returns to them.
    @Test func aScreenOfTheAppsSettingsIsPushedOverThem() async throws {
        let (driver, _, coordinator) = await show()
        defer { withExtendedLifetime(coordinator) {} }
        defer { driver.close() }
        let companionTitle = FrontendStrings.uiPanelConfigDashboardCompanionMain
        let root = driver.depth
        let companion = try await #require(driver.accessibilityLabels().first { $0.contains(companionTitle) })
        await #expect(driver.tapButton(titled: companion))
        let pushedTheApps = await driver.waitUntil {
            driver.depth == root + 1 && driver.topTitle == companionTitle
        }
        #expect(pushedTheApps)

        await #expect(driver.tapButton(titled: SettingsItem.location.title))

        let pushedTheScreen = await driver.waitUntil {
            driver.depth == root + 2 && driver.topTitle == L10n.SettingsDetails.Location.title
        }
        #expect(pushedTheScreen, "On top: \(driver.topTitle ?? "-")")

        await driver.pop()
        let backToTheApps = await driver.waitUntil { driver.topTitle == companionTitle }
        #expect(backToTheApps, "On top: \(driver.topTitle ?? "-")")
    }

    /// Behind their row, the app's own settings still present and search.
    @Test func theAppsSettingsPresentAndSearchBehindTheirRow() async throws {
        let (driver, _, coordinator) = await show(height: 6000)
        defer { withExtendedLifetime(coordinator) {} }
        defer { driver.close() }
        let companionTitle = FrontendStrings.uiPanelConfigDashboardCompanionMain
        let aboutTitle = L10n.Settings.NavigationBar.AboutButton.title
        let companion = try await #require(driver.accessibilityLabels().first { $0.contains(companionTitle) })
        await #expect(driver.tapButton(titled: companion))
        let pushedTheApps = await driver.waitUntil { driver.topTitle == companionTitle }
        #expect(pushedTheApps)

        await #expect(driver.tapButton(titled: aboutTitle))
        let presentedAbout = await driver.waitUntil { driver.presented != nil }
        #expect(presentedAbout)
        await driver.dismissPresented()

        let allRows = driver.rows.count
        await driver.search(SettingsItem.location.title)
        let filtered = await driver.waitUntil { driver.rows.count < allRows }
        #expect(filtered, "Rows: \(driver.rows.count) of \(allRows)")
    }

    @Test func theMarketplaceIsPushed() async throws {
        let (driver, _, coordinator) = await show()
        defer { withExtendedLifetime(coordinator) {} }
        defer { driver.close() }

        let root = driver.depth
        await #expect(driver.tapButton(titled: ConfigDashboardPage.marketplace.title))
        let pushed = await driver.waitUntil { driver.depth > root }
        #expect(pushed)
    }

    /// The app draws every page the settings list today; one it does not is said, and not opened.
    @Test func aPageTheAppDoesNotDrawIsSaid() async {
        let driver = await SwiftUIScreenDriver.show(
            List {}.modifier(SettingsListChrome(
                title: "Settings",
                isRoot: true,
                searchText: .constant(""),
                unavailablePage: .constant("Another page")
            ))
        )
        defer { driver.close() }

        let said = await driver.waitUntil { driver.alert != nil }
        #expect(said)
        #expect(driver.alert?.message == L10n.NativeHome.Unsupported.feature("Another page"))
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

    /// A page that is under another one, as the backups are under the system's, is found by its name.
    @Test func aSearchFindsThePagesUnderHomeAssistantsPages() async throws {
        let (driver, _, coordinator) = await show()
        defer { withExtendedLifetime(coordinator) {} }
        defer { driver.close() }
        let title = NativeSettingsSubpage.labels.title

        await #expect(!driver.accessibilityLabels().contains(title))
        await driver.search(title)
        let labels = await driver.accessibilityLabels()
        #expect(labels.contains(title))
        #expect(labels.contains { $0.contains(L10n.NativeHome.Settings.HomeAssistant.header) })

        let root = driver.depth
        await #expect(driver.tapButton(titled: title))
        let pushed = await driver.waitUntil { driver.depth > root }
        #expect(pushed)
    }

    /// The blueprints are a tab of the automations' in the frontend, with no entry in its
    /// settings: the app lists their page after the automations', and a search finds it by name.
    @Test func theBlueprintsAreListedAndPushedAndFoundByTheirName() async throws {
        let (driver, _, coordinator) = await show()
        defer { withExtendedLifetime(coordinator) {} }
        defer { driver.close() }
        let title = FrontendStrings.uiPanelConfigBlueprintCaption

        let labels = await driver.accessibilityLabels()
        let automations = try #require(labels.firstIndex { $0.contains(ConfigDashboardPage.automations.title) })
        let blueprints = try #require(labels.firstIndex { $0 == title })
        #expect(blueprints > automations)

        let root = driver.depth
        await #expect(driver.tapButton(titled: title))
        let pushed = await driver.waitUntil { driver.depth > root }
        #expect(pushed)
        await driver.popToRoot()

        await driver.search(title)
        let found = await driver.accessibilityLabels()
        #expect(found.contains { $0 == title })
    }

    /// Searched for by something else, the automations' page comes without the blueprints' row.
    @Test func theBlueprintsRowIsShownInASearchForItsNameOnly() {
        #expect(SettingsView.blueprintsMatch(searchQuery: nil))
        #expect(SettingsView.blueprintsMatch(searchQuery: "blueprint"))
        #expect(SettingsView.blueprintsMatch(searchQuery: FrontendStrings.uiPanelConfigBlueprintCaption))
        #expect(!SettingsView.blueprintsMatch(searchQuery: ConfigDashboardPage.automations.title))
        #expect(!SettingsView.blueprintsMatch(searchQuery: "zones"))
    }

    /// A language can name the blueprints in the list by a word the automations' own row lacks.
    @Test func theBlueprintsAreFoundWhenTheAutomationsAreNot() {
        let groups: [[ConfigDashboardPage]] = [[.automations, .areas], [.people]]
        let pages = { SettingsView.homeAssistantPages(groups, matching: $0, blueprintsTitle: "Projetos") }

        #expect(!SettingsView.isShown(.automations, searchQuery: "projeto"))
        #expect(pages("projeto") == [[.automations]])
        #expect(pages(ConfigDashboardPage.people.title) == [[.people]])
        #expect(pages("no such page").isEmpty)
        #expect(pages(nil) == groups)
        #expect(SettingsView.homeAssistantPagesMatch(
            groups,
            searchQuery: FrontendStrings.uiPanelConfigBlueprintCaption
        ))
        #expect(!SettingsView.homeAssistantPagesMatch(groups, searchQuery: "no such page"))
    }

    /// The settings are a sheet themselves on a wide screen: an automation opened from them is
    /// still edited over the whole screen.
    @Test func anAutomationsEditorCoversTheSettings() async throws {
        let (driver, viewModel, coordinator) = await show()
        defer { withExtendedLifetime(coordinator) {} }
        defer { driver.close() }

        viewModel.router.openPage("/config/automation/edit/new")
        let covered = await driver.waitUntil { driver.isCovered }
        #expect(covered)
        await driver.settle()
        #expect(viewModel.router.isCoveredBySettings)
        #expect(viewModel.router.editor != nil)

        viewModel.router.editor = nil
        let closed = await driver.waitUntil { driver.presented == nil }
        #expect(closed)
        #expect(viewModel.router.isCoveredBySettings)
    }

    /// On a wide screen the settings are a sheet: the editor covers it, and leaves it up when it closes.
    @Test func anAutomationsEditorCoversTheSettingsSheetAndReturnsToIt() async throws {
        let (driver, viewModel, coordinator) = await show(inSheet: true)
        defer { withExtendedLifetime(coordinator) {} }
        defer { driver.close() }
        let settingsAreUp = await driver.waitUntil {
            driver.presented != nil && viewModel.router.isCoveredBySettings
        }
        #expect(settingsAreUp)
        let sheet = try #require(driver.presented)
        #expect(!driver.isCovered)

        viewModel.router.openPage("/config/automation/edit/new")
        let covered = await driver.waitUntil { driver.isCovered }
        #expect(covered)
        #expect(sheet.presentingViewController != nil)

        viewModel.router.editor = nil
        let returned = await driver.waitUntil { driver.presented === sheet }
        #expect(returned)
        #expect(viewModel.router.isCoveredBySettings)
    }

    /// The plus of the automations' page asks what to start from, and opens the editor over the
    /// settings instead of pushing it onto them.
    @Test func anAutomationCreatedInTheSettingsIsEditedOverThem() async throws {
        let (driver, viewModel, coordinator) = await show()
        defer { withExtendedLifetime(coordinator) {} }
        defer { driver.close() }
        let root = driver.depth
        await #expect(driver.tapButton(titled: ConfigDashboardPage.automations.title))
        let pushed = await driver.waitUntil { driver.depth > root }
        #expect(pushed)
        let depth = driver.depth
        _ = await driver.accessibilityLabels()

        await driver.tapBarButton(titled: FrontendStrings.uiPanelConfigAutomationPickerAddAutomation)
        let asked = await driver.waitUntil { driver.presented != nil }
        #expect(asked)
        let sheet = try #require(driver.presented?.view)
        let empty = try await #require(driver.accessibilityLabels().first {
            $0.contains(FrontendStrings.uiPanelConfigAutomationDialogNewCreateEmpty)
        })
        await #expect(driver.tapButton(titled: empty, in: sheet))

        let covered = await driver.waitUntil { driver.isCovered }
        #expect(covered)
        #expect(viewModel.router.editor?.route.hasSuffix("/config/automation/edit/new") == true)

        viewModel.router.editor = nil
        let closed = await driver.waitUntil { driver.presented == nil }
        #expect(closed)
        #expect(driver.depth == depth)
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
    ///
    /// - Parameter inSheet: whether they are a sheet over another screen, as on a wide one.
    private func show(
        height: CGFloat = 1400,
        inSheet: Bool = false
    ) async -> (SwiftUIScreenDriver, NativeHomeViewModel, MockAppCoordinator) {
        let viewModel = await NativeHomeStubServer.install(
            reply: NativeHomeStubServer.homeReply(components: [
                "conversation",
                "energy",
                "cloud",
                "marketplace",
                "zone",
            ])
        ).loadedViewModel()
        let coordinator = MockAppCoordinator()
        coordinator.frontend = NativeHomeFrontend(viewModel: viewModel, showRoot: {})
        let presenter = AppSettingsPresenter()
        presenter.appCoordinator = coordinator
        let settings = SettingsView(
            recentAlerts: RecentServerAlertsObserver(fetch: { [] }),
            nativeHome: NativeHomeState(isEnabled: true)
        )
        .environment(\.appSettingsPresenter, presenter)
        .injectingViewControllerProvider()
        let screen = inSheet
            ? AnyView(Color.clear.sheet(isPresented: .constant(true)) { settings })
            : AnyView(settings)
        let driver = await SwiftUIScreenDriver.show(
            screen,
            size: CGSize(width: 390, height: height),
            inNavigationStack: false
        )
        return (driver, viewModel, coordinator)
    }
}
