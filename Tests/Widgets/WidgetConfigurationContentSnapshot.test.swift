@testable import HomeAssistant

import Foundation
import Shared
import SharedTesting

import SwiftUI
import Testing
import WidgetKit

/// What each widget configuration draws for an entry: the content closure WidgetKit calls, which
/// picks between the widget's tiles, its empty state and, for a gauge that runs a script, a button.
///
/// `.isolatedEnvironment`: the calendar widget reads `Current.calendar`, fixed here to UTC so the
/// images come out the same in every time zone. Nothing renders the last update time.
@Suite(.isolatedEnvironment { environment in
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
    calendar.locale = Locale(identifier: "en_US_POSIX")
    environment.calendar = { calendar }
})
struct WidgetConfigurationContentSnapshotTests {
    private static var items: [MagicItem] {
        WidgetPreviewSample.entities.prefix(4).map(\.magicItem)
    }

    // MARK: - Gauge

    @available(iOS 18, *)
    @MainActor @Test func aGaugeThatRunsAScriptIsAButton() {
        let entry = Self.gaugeEntry(script: IntentScriptEntity(
            id: "1-script.morning",
            entityId: "script.morning",
            serverId: "1",
            serverName: "Home",
            displayString: "Morning",
            iconName: "play"
        ))
        assertLightDarkSnapshots(
            of: WidgetGauge().content(for: entry).environment(\.widgetFamily, .systemSmall),
            layout: .fixed(width: 160, height: 160)
        )
    }

    /// Asked to run a script without one picked, the gauge is drawn on its own.
    @available(iOS 18, *)
    @MainActor @Test func aGaugeWithoutAScriptIsDrawnOnItsOwn() {
        assertLightDarkSnapshots(
            of: WidgetGauge().content(for: Self.gaugeEntry(script: nil)).environment(\.widgetFamily, .systemSmall),
            layout: .fixed(width: 160, height: 160)
        )
    }

    // MARK: - Custom

    @available(iOS 18, *)
    @MainActor @Test func aCustomWidgetDrawsItsTiles() {
        let entry = WidgetCustomEntry(
            date: Date(timeIntervalSince1970: 0),
            widget: CustomWidget(id: "custom", name: "Custom", items: Self.items),
            magicItemInfoProvider: WidgetPreviewMagicItemProvider(),
            entitiesState: WidgetPreviewSample.entitiesState(for: Self.items),
            showLastUpdateTime: false,
            showStates: true
        )
        assertLightDarkSnapshots(
            of: WidgetCustom().content(for: entry).environment(\.widgetFamily, .systemMedium),
            layout: .fixed(width: 350, height: 160)
        )
    }

    @available(iOS 18, *)
    @MainActor @Test func aCustomWidgetWithoutAWidgetOffersToCreateOne() {
        let entry = WidgetCustomEntry(
            date: Date(timeIntervalSince1970: 0),
            widget: nil,
            magicItemInfoProvider: WidgetPreviewMagicItemProvider(),
            entitiesState: [:],
            showLastUpdateTime: false,
            showStates: true
        )
        assertLightDarkSnapshots(
            of: WidgetCustom().content(for: entry).environment(\.widgetFamily, .systemSmall),
            layout: .fixed(width: 160, height: 160)
        )
    }

    /// A widget whose items were all removed shows its empty state inside the container.
    @available(iOS 18, *)
    @MainActor @Test func aCustomWidgetWithoutItemsShowsItsEmptyState() {
        let entry = WidgetCustomEntry(
            date: Date(timeIntervalSince1970: 0),
            widget: CustomWidget(id: "custom", name: "Custom", items: []),
            magicItemInfoProvider: WidgetPreviewMagicItemProvider(),
            entitiesState: [:],
            showLastUpdateTime: false,
            showStates: true
        )
        assertLightDarkSnapshots(
            of: WidgetCustom().content(for: entry).environment(\.widgetFamily, .systemSmall),
            layout: .fixed(width: 160, height: 160)
        )
    }

    // MARK: - Common controls

    @available(iOS 18, *)
    @MainActor @Test func theCommonControlsDrawThePredictedTiles() {
        let entry = WidgetCommonlyUsedEntitiesEntry(
            date: Date(timeIntervalSince1970: 0),
            items: Self.items,
            magicItemInfoProvider: WidgetPreviewMagicItemProvider(),
            entitiesState: WidgetPreviewSample.entitiesState(for: Self.items),
            showLastUpdateTime: false,
            showStates: true,
            serverName: "Home"
        )
        assertLightDarkSnapshots(
            of: WidgetCommonlyUsedEntities().content(for: entry).environment(\.widgetFamily, .systemMedium),
            layout: .fixed(width: 350, height: 160)
        )
    }

    @available(iOS 18, *)
    @MainActor @Test func theCommonControlsWithoutAPredictionExplainWhy() {
        let entry = WidgetCommonlyUsedEntitiesEntry(
            date: Date(timeIntervalSince1970: 0),
            items: [],
            magicItemInfoProvider: WidgetPreviewMagicItemProvider(),
            entitiesState: [:],
            showLastUpdateTime: false,
            showStates: true,
            serverName: nil
        )
        assertLightDarkSnapshots(
            of: WidgetCommonlyUsedEntities().content(for: entry).environment(\.widgetFamily, .systemMedium),
            layout: .fixed(width: 350, height: 160)
        )
    }

    // MARK: - Entities

    @available(iOS 18, *)
    @MainActor @Test func theEntitiesWidgetDrawsItsTiles() {
        let entry = WidgetEntitiesEntry(
            date: Date(timeIntervalSince1970: 0),
            items: Self.items,
            magicItemInfoProvider: WidgetPreviewMagicItemProvider(),
            entitiesState: WidgetPreviewSample.entitiesState(for: Self.items),
            showLastUpdateTime: false,
            serverName: "Home"
        )
        assertLightDarkSnapshots(
            of: WidgetEntities().content(for: entry).environment(\.widgetFamily, .systemMedium),
            layout: .fixed(width: 350, height: 160)
        )
    }

    @available(iOS 18, *)
    @MainActor @Test func anEntitiesWidgetWithoutEntitiesExplainsItIsNotConfigured() {
        let entry = WidgetEntitiesEntry(
            date: Date(timeIntervalSince1970: 0),
            items: [],
            magicItemInfoProvider: WidgetPreviewMagicItemProvider(),
            entitiesState: [:],
            showLastUpdateTime: false,
            serverName: nil
        )
        assertLightDarkSnapshots(
            of: WidgetEntities().content(for: entry).environment(\.widgetFamily, .systemSmall),
            layout: .fixed(width: 160, height: 160)
        )
    }

    // MARK: - Calendar

    @available(iOS 18, *)
    @MainActor @Test func theCalendarWidgetListsTheEntrysEvents() {
        let calendar = Current.calendar()
        let referenceDate = WidgetCalendarPreviewSample.referenceDate
        let entry = WidgetCalendarEntry(
            date: referenceDate,
            events: WidgetCalendarEvent.upcoming(
                WidgetCalendarPreviewSample.events(referenceDate: referenceDate, calendar: calendar),
                at: referenceDate,
                limit: WidgetFamilySizes.calendarSize(for: .systemMedium),
                calendar: calendar
            ),
            calendarCount: 2,
            showsCalendarName: true,
            serverId: "1"
        )
        assertLightDarkSnapshots(
            of: WidgetCalendar().content(for: entry).environment(\.widgetFamily, .systemMedium),
            layout: .fixed(width: 350, height: 160)
        )
    }

    // MARK: - Helpers

    @available(iOS 17, *)
    private static func gaugeEntry(script: IntentScriptEntity?) -> WidgetGaugeEntry {
        WidgetGaugeEntry(
            gaugeType: .normal,
            value: 0.42,
            valueLabel: "42%",
            label: nil,
            min: "0",
            max: "100",
            runScript: true,
            script: script,
            showConfirmationNotification: true
        )
    }
}
