import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

@Suite(.sharedState)
@MainActor
struct WidgetTileActionDefaultsSectionTests {
    @Test func changingTheDefaultsStoresThemAndReloadsWidgets() throws {
        let suiteName = "io.home-assistant.tests.\(UUID().uuidString)"
        let prefs = try #require(UserDefaults(suiteName: suiteName))
        defer { prefs.removePersistentDomain(forName: suiteName) }
        let store = SettingsStore(prefs: prefs)
        store.widgetTileActionDefaults = .init(iconAction: .toggle)
        var reloads = 0

        let viewModel = WidgetTileActionDefaultsViewModel(store: store, reloadWidgets: { reloads += 1 })
        #expect(viewModel.defaults == .init(iconAction: .toggle))

        viewModel.defaults.tapAction = .nothing
        #expect(store.widgetTileActionDefaults == .init(iconAction: .toggle, tapAction: .nothing))
        #expect(reloads == 1)

        viewModel.defaults.tapAction = .nothing
        #expect(reloads == 1)
    }

    @Test func offersTheBehaviorsEveryEntityShares() {
        #expect(WidgetTileActionDefaults.offeredActions == [.default, .moreInfoDialog, .toggle, .nothing])
    }

    @Test func pickingABehaviorFromTheMenuSelectsIt() async {
        final class Box {
            var action: ItemAction = .default
        }
        let box = Box()
        let driver = await SwiftUIScreenDriver.show(List {
            WidgetTileActionMenuItems(selection: Binding(get: { box.action }, set: { box.action = $0 }))
        })
        defer { driver.close() }

        let tapped = await driver.tapButton(titled: ItemAction.toggle.name)
        #expect(tapped)
        #expect(box.action == .toggle)
    }
}
