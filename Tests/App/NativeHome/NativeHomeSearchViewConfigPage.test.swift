import Foundation
import HADashboardUIKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// A page of Home Assistant's settings found by the native home's search: one the app draws is
/// pushed over the page the search was opened from.
///
/// `.sharedState`: the search fills its list from its own task, and the native home's server is
/// installed in the shared `Current`.
@Suite(.sharedState)
@MainActor
struct NativeHomeSearchViewConfigPageTests {
    @Test func aSettingsPageTheAppDrawsIsPushed() async throws {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let areas = try #require(NativeHomeSearchViewRenderTests.setting(.areas))
        viewModel.sidebarSearchItems = { [areas] }
        var leftTab = false
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeSearchView(viewModel: viewModel, leaveTab: { leftTab = true }),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        await driver.search(areas.title)
        await driver.tapRow(IndexPath(item: 0, section: 0))

        #expect(leftTab)
        // Over a page that shows no pushed screens it opens in a sheet of its own.
        let pushed = await driver.waitUntil {
            viewModel.router.path.contains(NativeSettingsPage.registries(.areas).route)
                || viewModel.router.areaSheet?.route == NativeSettingsPage.registries(.areas).route
        }
        #expect(pushed)
    }
}
