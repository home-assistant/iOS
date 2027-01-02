import Foundation
import HADashboardUIKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The native home's search on screen: what it lists for a query, and where each kind of result
/// leads, from the search tab and from the sheet a menu opens.
///
/// `.sharedState`: the search fills its list from its own task.
@Suite(.sharedState)
@MainActor
struct NativeHomeSearchViewRenderTests {
    @Test func aQueryThatFindsNothingSaysSo() async throws {
        let viewModel = NativeHomeViewModel(server: ServerFixture.standard)
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeSearchView(viewModel: viewModel),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        await driver.search("zzzz nothing")

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains { $0.contains("zzzz nothing") })
        #expect(driver.rows.isEmpty)
        await driver.tapBarButton()
    }

    @Test func aPageOpensInTheTabTheSearchLeavesFor() async throws {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        viewModel.sidebarSearchItems = {
            [DashboardSearchItem(kind: .page, target: .page("/energy"), title: "Energy", icon: .lightningBoltIcon)]
        }
        var opened: [String?] = []
        viewModel.router.onMove = { opened.append($0) }
        var leftTab = false
        let driver = await show(viewModel, leaveTab: { leftTab = true })
        defer { driver.close() }

        await driver.search("Energy")
        await driver.tapRow(IndexPath(item: 0, section: 0))

        #expect(leftTab)
        let moved = await driver.waitUntil { opened.contains("/energy") }
        #expect(moved)
    }

    @Test func anAreaOpensItsViewAndAnEntityItsDetails() async throws {
        let viewModel = NativeHomeViewModel(server: ServerFixture.standard)
        viewModel.sidebarSearchItems = {
            [
                DashboardSearchItem(kind: .area, target: .area("kitchen"), title: "Kitchen"),
                DashboardSearchItem(kind: .entity, target: .entity("light.nowhere"), title: "Nowhere light"),
            ]
        }
        var leftTab = 0
        let driver = await show(viewModel, leaveTab: { leftTab += 1 })
        defer { driver.close() }

        // An entity's details open over the search, which stays.
        await driver.search("Nowhere light")
        await driver.tapRow(IndexPath(item: 0, section: 0))
        #expect(leftTab == 0)
        #expect(viewModel.router.unsupportedAction?.message == FrontendStrings.uiCardCommonEntityNotFound)

        await driver.search("Kitchen")
        await driver.tapRow(IndexPath(item: 0, section: 0))
        #expect(leftTab == 1)
    }

    @Test func inASheetAnEntityIsShownOnceTheSearchHasGone() async throws {
        let viewModel = NativeHomeViewModel(server: ServerFixture.standard)
        viewModel.sidebarSearchItems = {
            [DashboardSearchItem(kind: .entity, target: .entity("light.nowhere"), title: "Nowhere light")]
        }
        let driver = await show(viewModel, leaveTab: nil)
        defer { driver.close() }

        await driver.search("Nowhere light")
        await driver.tapRow(IndexPath(item: 0, section: 0))

        let said = await driver.waitUntil { viewModel.router.unsupportedAction != nil }
        #expect(said)
    }

    @Test func aDeviceAndAPageOfTheSettingsAreNotForWhoeverIsNoAdministrator() async throws {
        let viewModel = NativeHomeViewModel(server: ServerFixture.standard)
        let marketplace = try #require(Self.setting(.marketplace))
        viewModel.sidebarSearchItems = {
            [DashboardSearchItem(kind: .device, target: .device("hue"), title: "Hue bridge"), marketplace]
        }
        let driver = await show(viewModel, leaveTab: {})
        defer { driver.close() }

        await driver.search("Hue bridge")
        await driver.tapRow(IndexPath(item: 0, section: 0))
        // The device's page is one of the settings', which are an administrator's: whoever is
        // not one (nobody is known here yet) is told the page is not theirs to open.
        let address = RegistriesRoute.device(deviceId: "hue").address
        let device = await driver.waitUntil { viewModel.router.unsupportedAction != nil }
        #expect(device)
        #expect(viewModel.router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page(address))
        viewModel.router.unsupportedAction = nil

        await driver.search(marketplace.title)
        await driver.tapRow(IndexPath(item: 0, section: 0))
        let page = await driver.waitUntil { viewModel.router.unsupportedAction != nil }
        #expect(page)
        #expect(
            viewModel.router.unsupportedAction?.message
                == L10n.NativeHome.Unsupported.page(ConfigDashboardPage.marketplace.path)
        )
    }

    @Test func anAppSettingOpensTheAppsSettingsOnIt() async throws {
        let viewModel = NativeHomeViewModel(server: ServerFixture.standard)
        let presenter = AppSettingsPresenter()
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeSearchView(viewModel: viewModel, leaveTab: {})
                .environment(\.appSettingsPresenter, presenter),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        await driver.search(SettingsItem.servers.title)
        await driver.tapRow(IndexPath(item: 0, section: 0))

        let opened = await driver.waitUntil { presenter.isSheetPresented }
        #expect(opened)
        #expect(presenter.requestedItem == .servers)
        #expect(NativeHomeSearchSettings.homeAssistantPage("app.servers") == nil)
    }

    private func show(_ viewModel: NativeHomeViewModel, leaveTab: (() -> Void)?) async -> SwiftUIScreenDriver {
        await SwiftUIScreenDriver.show(
            NativeHomeSearchView(viewModel: viewModel, leaveTab: leaveTab),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
    }

    /// The search's result for a page of Home Assistant's settings.
    static func setting(_ page: ConfigDashboardPage) -> DashboardSearchItem? {
        NativeHomeSearchSettings.items(hass: HomeAssistantSnapshot(
            components: ["cloud", "marketplace", "zone"],
            user: DashboardUser(id: "u", isAdmin: true)
        ))
        .first { $0.title == page.title }
    }
}
