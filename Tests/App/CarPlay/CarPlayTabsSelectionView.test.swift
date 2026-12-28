@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Renders the CarPlay tab picker with built-in, Quick Access folder and tab-only folder tabs, and
/// re-renders it as tabs are turned on and off.
///
/// `.sharedState`: which tabs there are depends on `Current.isTestFlight`.
@Suite(.sharedState)
@MainActor
struct CarPlayTabsSelectionViewTests {
    private func viewModel() -> CarPlayConfigurationViewModel {
        let viewModel = CarPlayConfigurationViewModel()
        viewModel.addFolder(named: "Errands")
        viewModel.addTabFolder(named: "Commute")
        return viewModel
    }

    @Test func rendersActiveAndInactiveTabsAndTogglesThem() {
        let viewModel = viewModel()
        let host = CarPlaySwiftUIHost(NavigationStack { CarPlayTabsSelectionView(viewModel: viewModel) })
        defer { host.close() }

        #expect(viewModel.config.tabs.contains { $0.folderId != nil })
        #expect(!viewModel.config.tabs.contains(.domains))
        #expect(viewModel.config.tabs.contains(.quickAccess))

        // What tapping the inactive Domains row and the active Quick Access row does: SwiftUI rows
        // don't expose accessibility elements to activate in a hosted unit test, so the test drives
        // the view model and re-renders the screen in each state.
        viewModel.updateTab(.domains, active: true)
        host.layout()
        #expect(viewModel.config.tabs.contains(.domains))

        viewModel.updateTab(.quickAccess, active: false)
        host.layout()
        #expect(!viewModel.config.tabs.contains(.quickAccess))
    }

    /// With every tab active there is no inactive section at all.
    @Test func rendersWithoutInactiveTabs() {
        let viewModel = CarPlayConfigurationViewModel()
        CarPlayTab.allCases.forEach { viewModel.updateTab($0, active: true) }
        let host = CarPlaySwiftUIHost(NavigationStack { CarPlayTabsSelectionView(viewModel: viewModel) })
        defer { host.close() }

        #expect(Set(viewModel.config.tabs) == Set(CarPlayTab.allCases))
    }

    @Test func labsTabsAreMarked() {
        assertLightDarkSnapshots(
            of: NavigationStack { CarPlayTabsSelectionView(viewModel: CarPlayConfigurationViewModel()) },
            drawHierarchyInKeyWindow: true,
            layout: .fixed(width: 390, height: 600)
        )
    }

    /// The tabs limited to TestFlight are marked, both as active tabs and as ones to add.
    @Test func onlyTheLabsTabsHaveTheBadge() async {
        let viewModel = CarPlayConfigurationViewModel()
        let driver = await SwiftUIScreenDriver.show(CarPlayTabsSelectionView(viewModel: viewModel))
        defer { driver.close() }
        let badge = FrontendStrings.uiPanelConfigLabsCaption
        let labsTabs = CarPlayTab.allCases.filter(\.isLabs)
        #expect(labsTabs == [.home, .cameras])

        for isActive in [true, false] {
            labsTabs.forEach { viewModel.updateTab($0, active: isActive) }
            await driver.settle()
            let labels = await driver.accessibilityLabels().filter { $0.contains(badge) }
            let marked = CarPlayTab.allCases.filter { tab in labels.contains { $0.hasPrefix(tab.name) } }
            #expect(marked == labsTabs)
        }
    }

    // MARK: - Driving the screen

    /// Activates the plain-styled row button whose label starts with `name`.
    private func tapRow(named name: String, in driver: SwiftUIScreenDriver) async -> Bool {
        guard let label = await driver.accessibilityLabels().first(where: { $0.hasPrefix(name) }) else {
            return false
        }
        return await driver.tapButton(titled: label)
    }

    /// Tapping an inactive tab turns it on and tapping a built-in active one turns it off; a folder
    /// tab opens its folder, and active tabs can be reordered and deleted.
    @Test func rowsToggleOpenReorderAndDeleteTabs() async throws {
        let viewModel = viewModel()
        let driver = await SwiftUIScreenDriver.show(CarPlayTabsSelectionView(viewModel: viewModel))
        defer { driver.close() }
        let activeBefore = viewModel.config.tabs
        // Active tabs followed by the buttons that add a dashboard and a tab.
        try #require(driver.rowCount(inSection: 0) == activeBefore.count + 2)

        try await #require(tapRow(named: "Errands", in: driver))
        #expect(viewModel.config.tabs.count == activeBefore.count + 1)

        let commuteRow = try #require(viewModel.config.tabs.firstIndex { $0.folderId != nil })
        try await #require(driver.push(IndexPath(item: commuteRow, section: 0)))
        await driver.pop()

        let builtInRow = try #require(viewModel.config.tabs.firstIndex { $0.folderId == nil })
        let builtIn = viewModel.config.tabs[builtInRow]
        try await #require(tapRow(named: viewModel.config.name(for: builtIn), in: driver))
        #expect(!viewModel.config.tabs.contains(builtIn))

        let first = viewModel.config.tabs[0]
        await driver.moveRow(from: IndexPath(item: 0, section: 0), to: IndexPath(item: 1, section: 0))
        #expect(viewModel.config.tabs[1] == first)

        let count = viewModel.config.tabs.count
        try await #require(driver.swipeToDelete(IndexPath(item: 0, section: 0)))
        #expect(viewModel.config.tabs.count == count - 1)
    }

    /// The add button asks for a name: Cancel adds nothing, Add creates a tab named as typed.
    @Test func addingATabUsesTheTypedName() async throws {
        let viewModel = CarPlayConfigurationViewModel()
        let driver = await SwiftUIScreenDriver.show(CarPlayTabsSelectionView(viewModel: viewModel))
        defer { driver.close() }
        let tabs = viewModel.config.tabs
        let addRow = IndexPath(item: driver.rowCount(inSection: 0) - 1, section: 0)

        await driver.tapRow(addRow)
        await #expect(driver.waitUntil { driver.presented != nil })
        try await #require(driver.tapBarButton(titled: L10n.cancelLabel))
        await #expect(driver.waitUntil { driver.presented == nil })
        #expect(viewModel.config.tabs == tabs)

        await driver.tapRow(addRow)
        await #expect(driver.waitUntil { driver.presented != nil })
        await driver.type(" Gym ")
        try await #require(driver.tapBarButton(titled: L10n.CarPlay.Config.Tabs.Add.title))
        await #expect(driver.waitUntil { driver.presented == nil })
        let added = try #require(viewModel.config.tabs.last)
        #expect(viewModel.config.name(for: added) == "Gym")
    }
}
