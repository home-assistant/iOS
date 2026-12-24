@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Customize Tabs is a plain list until Edit is tapped, and a swipe hides one of its dashboards.
@MainActor
@Suite(.sharedState)
struct NativeTabBarCustomizeViewTests {
    @Test func theTabsAreNumberedOnlyWhileEditing() async throws {
        let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarCustomizeViewTests.edit")
        let driver = await SwiftUIScreenDriver.show(NativeTabBarCustomizeView(viewModel: viewModel))
        defer { driver.close() }
        let firstTab = L10n.TabBar.Customize.tabNumberD(1)

        let isNumbered = await shows(firstTab, driver)
        #expect(!isNumbered)
        #expect(driver.views(of: UICollectionView.self).allSatisfy { !$0.isEditing })

        try #require(driver.barButtons.count == 1)
        await driver.tapBarButton()

        let isNumberedWhileEditing = await shows(firstTab, driver)
        #expect(isNumberedWhileEditing)
        #expect(driver.views(of: UICollectionView.self).contains { $0.isEditing })
    }

    @Test func aSwipeHidesADashboard() async throws {
        let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarCustomizeViewTests.hide")
        let item = try #require((viewModel.tabItems + viewModel.moreItems).last(where: viewModel.canHide))
        let driver = await SwiftUIScreenDriver.show(NativeTabBarCustomizeView(viewModel: viewModel))
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        let label = try #require(labels.first { $0.contains(item.title) })
        let isHidden = await driver.performAccessibilityAction(L10n.TabBar.Customize.hide, onElementLabelled: label)
        #expect(isHidden)

        #expect(viewModel.hiddenItems.contains { $0.id == item.id })
    }

    @Test func aHiddenDashboardIsAddedBackWithoutEditing() async throws {
        let viewModel = NativeTabBarViewModel.preview(
            hiddenPanelPaths: ["logbook"],
            suiteName: "NativeTabBarCustomizeViewTests.show"
        )
        let item = try #require(viewModel.hiddenItems.first)
        let driver = await SwiftUIScreenDriver.show(NativeTabBarCustomizeView(viewModel: viewModel))
        defer { driver.close() }

        let isListed = await shows(item.title, driver)
        #expect(isListed)
        let isAdded = await driver.tapButton(titled: L10n.TabBar.Customize.show)
        #expect(isAdded)

        #expect(viewModel.hiddenItems.isEmpty)
        #expect((viewModel.tabItems + viewModel.moreItems).contains { $0.id == item.id })
    }

    private func shows(_ text: String, _ driver: SwiftUIScreenDriver) async -> Bool {
        await driver.accessibilityLabels().contains { $0.contains(text) }
    }
}
