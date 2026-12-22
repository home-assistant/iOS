@testable import HomeAssistant

import Foundation
import GRDB
import HAKit
@testable import Shared
import SharedTesting
import Testing
import WidgetKit

/// The custom widget's entries: which stored widget they draw, how many of its items fit the
/// family, and when its entities' states are fetched — plus the picker that lists the widgets.
///
/// `.isolatedEnvironment`: the database, servers, item info provider and API cache are installed
/// per test, and the stub connection answers the state fetches on the test's own task.
@Suite(.isolatedEnvironment)
struct WidgetCustomTimelineProviderTests {
    @available(iOS 17, *)
    private var provider: WidgetCustomTimelineProvider { .init() }

    @available(iOS 17, *)
    @Test func thePickerListsAndSearchesTheStoredWidgets() async throws {
        _ = try install(widgets: [
            CustomWidget(id: "a", name: "Kitchen", items: []),
            CustomWidget(id: "b", name: "Bedroom", items: []),
        ])
        let query = CustomWidgetAppEntityQuery()

        let suggested = try await query.suggestedEntities()
        #expect(Set(suggested.sections.flatMap(\.items).map(\.value.id)) == ["a", "b"])
        let matching = try await query.entities(matching: "kit")
        #expect(matching.sections.flatMap(\.items).map(\.value.name) == ["Kitchen"])
        let byId = try await query.entities(for: ["b"])
        #expect(byId.map(\.name) == ["Bedroom"])
        #expect(!String(describing: byId[0].displayRepresentation.title).isEmpty)

        _ = WidgetCustomAppIntent.parameterSummary
        _ = try await WidgetCustomAppIntent().perform()
    }

    /// A database without the widgets table offers nothing to pick rather than failing the picker.
    @available(iOS 17, *)
    @Test func thePickerOffersNothingWhenTheWidgetsCannotBeRead() async throws {
        try install(widgets: [])
        let database = try DatabaseQueue()
        Current.database = { database }
        let query = CustomWidgetAppEntityQuery()

        let suggested = try await query.suggestedEntities()
        #expect(suggested.sections.flatMap(\.items).isEmpty)
        let byId = try await query.entities(for: ["a"])
        #expect(byId.isEmpty)
    }

    // MARK: - Gallery

    /// The gallery draws a sample widget with states, sized for the family, and reads nothing.
    @available(iOS 17, *)
    @Test func theGalleryDrawsASampleWidget() async throws {
        let (_, connection) = try install(widgets: [CustomWidget(id: "stored", name: "Stored", items: [Self.light(0)])])
        let context = WidgetTestTimelineContext(family: .systemMedium, isPreview: true)

        let timeline = await provider.timeline(for: WidgetCustomAppIntent(), in: context)
        let entry = try #require(timeline.entries.first)
        #expect(timeline.policy == .never)
        #expect(entry.widget?.id == WidgetPreviewSample.serverId)
        #expect(entry.widget?.name == L10n.Widgets.Preview.Custom.title)
        #expect(entry.widget?.items.count == WidgetFamilySizes.sizeForPreview(for: .systemMedium))
        #expect(entry.entitiesState.count == entry.widget?.items.count)
        #expect(entry.showStates)
        #expect(!entry.showLastUpdateTime)

        let snapshot = await provider.snapshot(for: WidgetCustomAppIntent(), in: context)
        #expect(snapshot.widget?.id == WidgetPreviewSample.serverId)
        let placeholder = provider.placeholder(in: WidgetTestTimelineContext(family: .systemSmall))
        #expect(placeholder.widget?.items.count == WidgetFamilySizes.sizeForPreview(for: .systemSmall))
        #expect(connection.sent.isEmpty)
    }

    // MARK: - Snapshot

    /// The snapshot draws the configured widget, cut to what the family fits, without states.
    @available(iOS 17, *)
    @Test func theSnapshotDrawsTheConfiguredWidgetCutToTheFamily() async throws {
        let (_, connection) = try install(widgets: [
            CustomWidget(id: "first", name: "First", items: [Self.light(9)]),
            CustomWidget(id: "picked", name: "Picked", items: (0 ..< 10).map(Self.light)),
        ])
        let configuration = WidgetCustomAppIntent()
        configuration.widget = CustomWidgetEntity(id: "picked", name: "Picked")
        configuration.showLastUpdateTime = true
        configuration.showStates = false

        let entry = await provider.snapshot(for: configuration, in: WidgetTestTimelineContext(family: .systemSmall))
        #expect(entry.widget?.id == "picked")
        #expect(entry.widget?.name == "Picked")
        #expect(entry.widget?.items == (0 ..< WidgetFamilySizes.size(for: .systemSmall)).map(Self.light))
        #expect(entry.entitiesState.isEmpty)
        #expect(entry.showLastUpdateTime)
        #expect(!entry.showStates)
        #expect(connection.sent.isEmpty)
    }

    /// A widget that hasn't been picked yet draws the first stored one.
    @available(iOS 17, *)
    @Test func anUnconfiguredWidgetDrawsTheFirstStoredOne() async throws {
        try install(widgets: [CustomWidget(id: "only", name: "Only", items: [Self.light(1)])])
        let entry = await provider.snapshot(for: WidgetCustomAppIntent(), in: WidgetTestTimelineContext())
        #expect(entry.widget?.id == "only")
        #expect(entry.widget?.items == [Self.light(1)])
    }

    /// A picked widget that was deleted draws an empty stand-in rather than another widget.
    @available(iOS 17, *)
    @Test func aDeletedWidgetDrawsAnEmptyStandIn() async throws {
        try install(widgets: [CustomWidget(id: "other", name: "Other", items: [Self.light(1)])])
        let configuration = WidgetCustomAppIntent()
        configuration.widget = CustomWidgetEntity(id: "deleted", name: "Deleted")
        let entry = await provider.snapshot(for: configuration, in: WidgetTestTimelineContext())
        #expect(entry.widget?.id == "Uknown")
        #expect(entry.widget?.items.isEmpty == true)
    }

    /// Without the widgets table there is no widget to draw.
    @available(iOS 17, *)
    @Test func aDatabaseThatCannotBeReadDrawsNoWidget() async throws {
        try install(widgets: [])
        let database = try DatabaseQueue()
        Current.database = { database }
        let timeline = await provider.timeline(for: WidgetCustomAppIntent(), in: WidgetTestTimelineContext())
        let entry = try #require(timeline.entries.first)
        #expect(entry.widget == nil)
        #expect(entry.entitiesState.isEmpty)
    }

    // MARK: - Timeline

    /// The timeline fetches the states of the items that have one, and reloads after 15 minutes.
    @available(iOS 17, *)
    @Test func theTimelineFetchesTheStatesOfItemsThatHaveOne() async throws {
        let widgetId = "states-\(UUID().uuidString)"
        defer { try? FileManager.default.removeItem(at: AppConstants.widgetCachedStates(widgetId: widgetId)) }
        let script = MagicItem(id: "script.morning", serverId: "custom-server", type: .script)
        let (_, connection) = try install(
            widgets: [CustomWidget(id: widgetId, name: "Lights", items: [Self.light(0), script])]
        ) { request in
            request.type.command == "states/light.light_0"
                ? .success(HAData(value: ["state": "on", "attributes": [String: Any]()]))
                : .failure(widgetStubUnexpected)
        }
        Current.date = { Date(timeIntervalSince1970: 2_000_000) }
        let configuration = WidgetCustomAppIntent()
        configuration.widget = CustomWidgetEntity(id: widgetId, name: "Lights")
        configuration.showStates = true

        let timeline = await provider.timeline(for: configuration, in: WidgetTestTimelineContext())
        let entry = try #require(timeline.entries.first)
        #expect(timeline.policy == .after(Date(timeIntervalSince1970: 2_000_000 + 15 * 60)))
        #expect(Array(entry.entitiesState.keys) == [Self.light(0)])
        #expect(entry.entitiesState[Self.light(0)]?.rawState == "on")
        #expect(connection.sentCommands == ["states/light.light_0"])
    }

    /// Tiles tapped one after another: the reload that follows a tile's action fetches the states
    /// again even though they were cached a moment before, instead of drawing the tile as it was
    /// and aiming its next tap at the state it already has.
    @available(iOS 17, *)
    @Test func aReloadRightAfterATilesActionFetchesTheStatesAgain() async throws {
        let widgetId = "rapid-\(UUID().uuidString)"
        defer { try? FileManager.default.removeItem(at: AppConstants.widgetCachedStates(widgetId: widgetId)) }
        var isOn = false
        let (_, connection) = try install(
            widgets: [CustomWidget(id: widgetId, name: "Lights", items: [Self.light(0)])]
        ) { request in
            if request.type.command == "call_service" {
                isOn = true
                return .success(.empty)
            }
            guard request.type.command == "states/light.light_0" else { return .failure(widgetStubUnexpected) }
            return .success(HAData(value: ["state": isOn ? "on" : "off", "attributes": [String: Any]()]))
        }
        let configuration = WidgetCustomAppIntent()
        configuration.widget = CustomWidgetEntity(id: widgetId, name: "Lights")
        configuration.showStates = true

        let before = await provider.timeline(for: configuration, in: WidgetTestTimelineContext())
        #expect(before.entries.first?.entitiesState[Self.light(0)]?.rawState == "off")

        let tap = CustomWidgetToggleAppIntent()
        tap.serverId = "custom-server"
        tap.domain = "light"
        tap.entityId = "light.light_0"
        tap.widgetShowingStates = true
        tap.targetValue = true
        _ = try await tap.perform()

        let after = await provider.timeline(for: configuration, in: WidgetTestTimelineContext())
        #expect(after.entries.first?.entitiesState[Self.light(0)]?.rawState == "on")
        #expect(connection.sentCommands == [
            "states/light.light_0", "call_service", "states/light.light_0", "states/light.light_0",
        ])
    }

    /// A widget waiting for a tap to be confirmed keeps its cached look, so it isn't held up by a
    /// round trip.
    @available(iOS 17, *)
    @Test func aWidgetAwaitingConfirmationSkipsTheStateFetch() async throws {
        let (_, connection) = try install(widgets: [CustomWidget(
            id: "pending",
            name: "Pending",
            items: [Self.light(0)],
            itemsStates: [Self.light(0).serverUniqueId: .pendingConfirmation]
        )])
        let configuration = WidgetCustomAppIntent()
        configuration.widget = CustomWidgetEntity(id: "pending", name: "Pending")
        configuration.showStates = true

        let timeline = await provider.timeline(for: configuration, in: WidgetTestTimelineContext())
        let entry = try #require(timeline.entries.first)
        #expect(entry.entitiesState.isEmpty)
        #expect(entry.widget?.itemsStates.isEmpty == false)
        #expect(connection.sent.isEmpty)
    }

    // MARK: - Helpers

    private static func light(_ index: Int) -> MagicItem {
        MagicItem(id: "light.light_\(index)", serverId: "custom-server", type: .entity)
    }

    @discardableResult
    private func install(
        widgets: [CustomWidget],
        _ respond: @escaping WidgetStubConnection.Responder = { _ in .failure(widgetStubUnexpected) }
    ) throws -> (Server, WidgetStubConnection) {
        let database = try SettingsTestDatabase.make()
        try database.write { db in
            for widget in widgets {
                try widget.insert(db)
            }
        }
        Current.database = { database }
        Current.magicItemProvider = { WidgetPreviewMagicItemProvider() }
        let servers = FakeServerManager()
        let server = servers.add(identifier: .init(rawValue: "custom-server"), serverInfo: .fake())
        Current.servers = servers
        let connection = WidgetStubConnection(respond: respond)
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        return (server, connection)
    }
}
