import Foundation
@testable import Shared
import SharedTesting
import Testing

/// The behaviors picked in widget settings for every entity tile replace an item's "Default" on
/// widgets only, where the entity can do them, and never an item's own choice.
@Suite(.sharedState)
struct MagicItemWidgetTileDefaultsTests {
    private static let light = MagicItem(id: "light.kitchen", serverId: "1", type: .entity)
    private static let sensor = MagicItem(id: "sensor.temperature", serverId: "1", type: .entity)
    private static let lightToggle = WidgetInteractionType.appIntent(.toggle(
        entityId: "light.kitchen",
        domain: "light",
        serverId: "1"
    ))

    @Test func builtInDefaultsKeepTheAppsOwnBehavior() {
        for item in [Self.light, Self.sensor] {
            #expect(item.widgetInteractionType(defaults: .builtIn) == item.widgetInteractionType)
            #expect(item.widgetTapInteractionType(defaults: .builtIn) == item.widgetTapInteractionType)
            #expect(item.controlsEntityFromWidget(defaults: .builtIn) == item.controlsEntityFromWidget)
            #expect(item.defaultIconAction(widgetDefaults: .builtIn) == item.defaultIconAction)
            #expect(item.defaultTapAction(widgetDefaults: .builtIn) == item.defaultTapAction)
        }
    }

    @Test func pickedDefaultsSwapTheHalvesOfTheTile() {
        let defaults = WidgetTileActionDefaults(iconAction: .moreInfoDialog, tapAction: .toggle)

        #expect(Self.light.defaultIconAction(widgetDefaults: defaults) == .moreInfoDialog)
        #expect(Self.light.defaultTapAction(widgetDefaults: defaults) == .toggle)
        #expect(Self.light.widgetInteractionType(defaults: defaults) == Self.light.widgetTapInteractionType)
        #expect(Self.light.widgetTapInteractionType(defaults: defaults) == Self.lightToggle)
        #expect(!Self.light.controlsEntityFromWidget(defaults: defaults))
    }

    @Test func nothingRefreshesTheTile() {
        let defaults = WidgetTileActionDefaults(iconAction: .nothing, tapAction: .nothing)

        #expect(Self.light.widgetInteractionType(defaults: defaults) == .appIntent(.refresh))
        #expect(Self.light.widgetTapInteractionType(defaults: defaults) == .appIntent(.refresh))
    }

    @Test func entitiesThatCannotDoTheDefaultKeepTheirOwn() {
        let defaults = WidgetTileActionDefaults(iconAction: .toggle, tapAction: .toggle)

        #expect(Self.sensor.defaultIconAction(widgetDefaults: defaults) == .moreInfoDialog)
        #expect(Self.sensor.defaultTapAction(widgetDefaults: defaults) == .moreInfoDialog)
        #expect(Self.sensor.widgetInteractionType(defaults: defaults) == Self.sensor.widgetInteractionType)
        #expect(Self.sensor.widgetTapInteractionType(defaults: defaults) == Self.sensor.widgetTapInteractionType)
    }

    /// A widget never knows `supported_features`, so a toggle that depends on them is not applied.
    @Test func toggleIsNotAppliedWhereItNeedsSupportedFeatures() {
        let defaults = WidgetTileActionDefaults(iconAction: .toggle, tapAction: .toggle)
        for id in ["camera.door", "media_player.tv", "climate.office", "cover.garage", "siren.alarm"] {
            let item = MagicItem(id: id, serverId: "1", type: .entity)
            #expect(item.defaultIconAction(widgetDefaults: defaults) == item.defaultIconAction, "\(id)")
            #expect(item.defaultTapAction(widgetDefaults: defaults) == .moreInfoDialog, "\(id)")
        }
    }

    @Test func anItemsOwnChoiceWinsOverTheDefaults() {
        var light = Self.light
        light.action = .toggle
        light.tapAction = .moreInfoDialog
        let defaults = WidgetTileActionDefaults(iconAction: .nothing, tapAction: .nothing)

        #expect(light.widgetInteractionType(defaults: defaults) == Self.lightToggle)
        #expect(light.widgetTapInteractionType(defaults: defaults) == Self.light.widgetTapInteractionType)
    }

    @Test func itemsWithoutAnEntityIgnoreTheDefaults() {
        var pipeline = MagicItem(id: "pipeline-1", serverId: "1", type: .assistPipeline)
        pipeline.assistPipelineId = "pipeline-1"
        let defaults = WidgetTileActionDefaults(iconAction: .nothing, tapAction: .nothing)

        #expect(pipeline.defaultIconAction(widgetDefaults: defaults) == .assist("1", "pipeline-1", true))
        #expect(pipeline.defaultTapAction(widgetDefaults: defaults) == .assist("1", "pipeline-1", true))
        #expect(pipeline.widgetInteractionType(defaults: defaults) == pipeline.widgetInteractionType)
        #expect(pipeline.widgetTapInteractionType(defaults: defaults) == pipeline.widgetTapInteractionType)
    }

    @Test func storeKeepsTheDefaults() throws {
        let suiteName = "io.home-assistant.tests.\(UUID().uuidString)"
        let prefs = try #require(UserDefaults(suiteName: suiteName))
        defer { prefs.removePersistentDomain(forName: suiteName) }
        let store = SettingsStore(prefs: prefs)

        #expect(store.widgetTileActionDefaults == .builtIn)

        let defaults = WidgetTileActionDefaults(iconAction: .moreInfoDialog, tapAction: .toggle)
        store.widgetTileActionDefaults = defaults
        #expect(store.widgetTileActionDefaults == defaults)

        prefs.set(Data("not json".utf8), forKey: "widgetTileActionDefaults")
        #expect(store.widgetTileActionDefaults == .builtIn)
    }
}
