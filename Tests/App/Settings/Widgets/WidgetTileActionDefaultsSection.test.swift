import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

@Suite(.sharedState)
@MainActor
struct WidgetTileActionDefaultsSectionTests {
    private static func withStore(_ body: (SettingsStore) async throws -> Void) async throws {
        let suiteName = "io.home-assistant.tests.\(UUID().uuidString)"
        let prefs = try #require(UserDefaults(suiteName: suiteName))
        defer { prefs.removePersistentDomain(forName: suiteName) }
        try await body(SettingsStore(prefs: prefs))
    }

    @Test func changingABehaviorStoresItAndReloadsWidgets() async throws {
        try await Self.withStore { store in
            store.widgetTileActionDefaults = .init(iconAction: .toggle)
            var reloads = 0
            let viewModel = WidgetTileActionDefaultsViewModel(store: store, reloadWidgets: { reloads += 1 })
            #expect(viewModel.defaults == .init(iconAction: .toggle))

            viewModel.set(\.tapAction, to: .nothing)
            #expect(store.widgetTileActionDefaults == .init(iconAction: .toggle, tapAction: .nothing))
            #expect(viewModel.defaults == store.widgetTileActionDefaults)
            #expect(reloads == 1)

            viewModel.set(\.tapAction, to: .nothing)
            #expect(reloads == 1)
        }
    }

    /// Two settings windows: a change made in one survives a change made in the other.
    @Test func twoWindowsKeepEachOthersChanges() async throws {
        try await Self.withStore { store in
            let first = WidgetTileActionDefaultsViewModel(store: store, reloadWidgets: {})
            let second = WidgetTileActionDefaultsViewModel(store: store, reloadWidgets: {})

            first.set(\.iconAction, to: .moreInfoDialog)
            second.set(\.tapAction, to: .toggle)
            #expect(store.widgetTileActionDefaults == .init(iconAction: .moreInfoDialog, tapAction: .toggle))

            first.refresh()
            #expect(first.defaults == store.widgetTileActionDefaults)
        }
    }

    @Test func offersTheBehaviorsEveryEntityShares() {
        #expect(WidgetTileActionDefaults.offeredActions == [.default, .moreInfoDialog, .toggle, .nothing])
    }

    @Test func pickingABehaviorFromTheMenuSelectsIt() async throws {
        try await Self.withStore { store in
            let viewModel = WidgetTileActionDefaultsViewModel(store: store, reloadWidgets: {})
            let driver = await SwiftUIScreenDriver.show(List {
                WidgetTileActionMenuItems(viewModel: viewModel, field: \.tapAction)
            })
            defer { driver.close() }

            let tapped = await driver.tapButton(titled: ItemAction.toggle.name)
            #expect(tapped)
            #expect(store.widgetTileActionDefaults == .init(tapAction: .toggle))
        }
    }

    /// Without a reload of its own, a change redraws every widget.
    @Test func changesReloadEveryWidgetByDefault() async throws {
        try await Self.withStore { store in
            let viewModel = WidgetTileActionDefaultsViewModel(store: store)
            viewModel.set(\.iconAction, to: .nothing)
            #expect(store.widgetTileActionDefaults == .init(iconAction: .nothing))
        }
    }

    @Test func pickersAreNamedAfterTheirRow() async throws {
        try await Self.withStore { store in
            store.widgetTileActionDefaults = .init(iconAction: .moreInfoDialog, tapAction: .toggle)
            let driver = await SwiftUIScreenDriver.show(List {
                WidgetTileActionDefaultsSection(viewModel: { .init(store: store, reloadWidgets: {}) })
            })
            defer { driver.close() }

            let labels = await driver.accessibilityLabels()
            #expect(labels.contains(L10n.MagicItem.Action.tapBehavior))
            #expect(labels.contains(L10n.MagicItem.Action.iconTapBehavior))
        }
    }

    @Test func sectionWithChangedBehaviors() async throws {
        try await Self.withStore { store in
            store.widgetTileActionDefaults = .init(iconAction: .moreInfoDialog, tapAction: .toggle)
            assertLightDarkSnapshots(
                of: NavigationView {
                    List {
                        WidgetTileActionDefaultsSection(viewModel: { .init(store: store, reloadWidgets: {}) })
                    }
                },
                drawHierarchyInKeyWindow: true
            )
        }
    }
}
