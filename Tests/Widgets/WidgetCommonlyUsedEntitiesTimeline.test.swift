@testable import HomeAssistant

import Foundation
import HAKit
@testable import Shared
import SharedTesting
import Testing
import WidgetKit

/// The common-controls widget's entries: the predicted entities it asks core for, the domains it
/// drops, the states it fetches, and the tiles it builds from them.
///
/// `.isolatedEnvironment`: servers, the API cache and the item info provider are installed per
/// test, and the stub connection answers on the test's own task and its child tasks.
@Suite(.isolatedEnvironment)
struct WidgetCommonlyUsedEntitiesTimelineTests {
    @available(iOS 17, *)
    private var provider: WidgetCommonlyUsedEntitiesTimelineProvider { .init() }

    /// Without a server, or with one that has no usable URL, or a prediction that fails, the widget
    /// has nothing to draw.
    @available(iOS 17, *)
    @Test func nothingIsPredictedWithoutAWorkingServer() async throws {
        Current.servers = FakeServerManager()
        let configuration = Self.configuration(serverId: "none")
        let withoutServer = await provider.fetchItems(family: .systemSmall, configuration: configuration)
        #expect(withoutServer.isEmpty)

        _ = install(serverId: "offline-\(UUID().uuidString)", offline: true) { _ in .failure(widgetStubUnexpected) }
        let offline = await provider.fetchItems(family: .systemSmall, configuration: configuration)
        #expect(offline.isEmpty)

        let failing = install(serverId: "failing-\(UUID().uuidString)") { _ in .failure(widgetStubUnexpected) }
        let failed = await provider.fetchItems(family: .systemSmall, configuration: configuration)
        #expect(failed.isEmpty)
        #expect(failing.sentCommands == ["usage_prediction/common_control"])
    }

    /// The gallery draws the sample entities, sized for the family, and asks core for nothing.
    @available(iOS 17, *)
    @Test func theGalleryDrawsTheSampleEntities() async throws {
        let serverId = "preview-\(UUID().uuidString)"
        let connection = install(serverId: serverId) { _ in .failure(widgetStubUnexpected) }
        let context = WidgetTestTimelineContext(family: .systemLarge, isPreview: true)

        let timeline = await provider.timeline(for: Self.configuration(serverId: serverId), in: context)
        let entry = try #require(timeline.entries.first)
        #expect(timeline.policy == .never)
        let sample = WidgetPreviewSample.entities
            .prefix(WidgetFamilySizes.sizeForPreview(for: .systemLarge))
            .map(\.magicItem)
        #expect(entry.items == sample)
        #expect(Set(entry.entitiesState.keys) == Set(WidgetPreviewSample.entitiesState(for: sample).keys))
        #expect(entry.serverName == nil)
        #expect(!entry.showLastUpdateTime)

        let snapshot = await provider.snapshot(for: Self.configuration(serverId: serverId), in: context)
        #expect(snapshot.items.count == entry.items.count)
        let placeholder = provider.placeholder(in: WidgetTestTimelineContext(family: .systemSmall))
        #expect(placeholder.items.count == min(
            WidgetPreviewSample.entities.count,
            WidgetFamilySizes.sizeForPreview(for: .systemSmall)
        ))
        #expect(connection.sent.isEmpty)
    }

    /// The snapshot draws the predicted entities without their states.
    @available(iOS 17, *)
    @Test func theSnapshotDrawsThePredictionWithoutStates() async throws {
        let serverId = "snapshot-\(UUID().uuidString)"
        let connection = install(serverId: serverId) { request in
            request.type.command == "usage_prediction/common_control"
                ? .success(HAData(value: ["entities": ["light.kitchen", "switch.fan"]]))
                : .failure(widgetStubUnexpected)
        }

        let entry = await provider.snapshot(
            for: Self.configuration(serverId: serverId),
            in: WidgetTestTimelineContext(family: .systemMedium)
        )
        #expect(entry.items.map(\.id) == ["light.kitchen", "switch.fan"])
        #expect(entry.items.allSatisfy { $0.serverId == serverId })
        #expect(entry.entitiesState.isEmpty)
        #expect(entry.serverName == "Fake Server")
        #expect(entry.showStates)
        #expect(entry.showLastUpdateTime)
        #expect(connection.sentCommands == ["usage_prediction/common_control"])
    }

    /// The timeline fetches each predicted entity's state, adds its unit, and reloads after 15
    /// minutes.
    @available(iOS 17, *)
    @Test func theTimelineFetchesThePredictedEntitiesStates() async throws {
        let serverId = "timeline-\(UUID().uuidString)"
        defer {
            try? FileManager.default.removeItem(
                at: AppConstants.widgetsCacheURL.appendingPathComponent("commonly-used-entities-\(serverId).json")
            )
        }
        let connection = install(serverId: serverId) { request in
            switch request.type.command {
            case "usage_prediction/common_control":
                .success(HAData(value: ["entities": ["light.kitchen", "sensor.power"]]))
            case "states/light.kitchen":
                .success(HAData(value: ["state": "on", "attributes": [String: Any]()]))
            case "states/sensor.power":
                .success(HAData(value: ["state": "12", "attributes": ["unit_of_measurement": "W"]]))
            default:
                .failure(widgetStubUnexpected)
            }
        }
        Current.date = { Date(timeIntervalSince1970: 3_000_000) }

        let timeline = await provider.timeline(
            for: Self.configuration(serverId: serverId),
            in: WidgetTestTimelineContext(family: .systemMedium)
        )
        let entry = try #require(timeline.entries.first)
        #expect(timeline.policy == .after(Date(timeIntervalSince1970: 3_000_000 + 15 * 60)))
        let light = MagicItem(id: "light.kitchen", serverId: serverId, type: .entity)
        let power = MagicItem(id: "sensor.power", serverId: serverId, type: .entity)
        #expect(entry.entitiesState[light]?.rawState == "on")
        #expect(entry.entitiesState[power]?.value == "12 W")
        #expect(entry.entitiesState[light]?.value.hasSuffix(" ") == false)
        #expect(Set(connection.sentCommands) == [
            "usage_prediction/common_control",
            "states/light.kitchen",
            "states/sensor.power",
        ])
        #expect(FileManager.default.fileExists(
            atPath: AppConstants.widgetsCacheURL
                .appendingPathComponent("commonly-used-entities-\(serverId).json").path
        ))
    }

    @available(iOS 17, *)
    @Test func theDomainPickerOffersEveryDomain() async throws {
        let query = WidgetDomainAppEntityQuery()
        let all = try await query.suggestedEntities()
        #expect(all.sections.flatMap(\.items).count == Domain.allCases.count)
        let matching = try await query.entities(matching: "light")
        #expect(matching.sections.flatMap(\.items).map(\.value.id).contains("light"))
        let byId = try await query.entities(for: ["light", "future_domain"])
        #expect(byId.map(\.id) == ["light", "future_domain"])
        #expect(byId.last?.name == "future_domain")
        #expect(!String(describing: byId[0].displayRepresentation.title).isEmpty)
        _ = WidgetCommonlyUsedEntitiesAppIntent.parameterSummary
    }

    // MARK: - Helpers

    @discardableResult
    private func install(
        serverId: String,
        offline: Bool = false,
        _ respond: @escaping WidgetStubConnection.Responder
    ) -> WidgetStubConnection {
        let servers = FakeServerManager()
        var info = ServerInfo.fake()
        if offline {
            info.connection.set(address: nil, for: .external)
        }
        let server = servers.add(identifier: .init(rawValue: serverId), serverInfo: info)
        Current.servers = servers
        Current.magicItemProvider = { WidgetPreviewMagicItemProvider() }
        let connection = WidgetStubConnection(respond: respond)
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        return connection
    }

    @available(iOS 17, *)
    private static func configuration(serverId: String) -> WidgetCommonlyUsedEntitiesAppIntent {
        let configuration = WidgetCommonlyUsedEntitiesAppIntent()
        configuration.server = .init(identifier: .init(rawValue: serverId))
        configuration.showStates = true
        configuration.showLastUpdateTime = true
        configuration.includedDomains = nil
        configuration.excludedDomains = nil
        return configuration
    }

    private final class EmptyInfoProvider: MagicItemProviderProtocol {
        func loadInformation(completion: @escaping ([String: [HAAppEntity]]) -> Void) {
            completion([:])
        }

        func loadInformation() async -> [String: [HAAppEntity]] { [:] }

        func getInfo(for item: MagicItem) -> MagicItem.Info? { nil }

        func getAreaName(for item: MagicItem) -> String? { nil }
    }
}
