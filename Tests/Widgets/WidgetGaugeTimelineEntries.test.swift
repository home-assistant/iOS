@testable import HomeAssistant

import Foundation
import GRDB
import HAKit
@testable import Shared
import SharedTesting
import Testing
import WidgetKit

/// The gauge widget's snapshot and timeline for each content source — an entity, a watch
/// complication and a template — plus the complication lookups the widget's pickers offer.
///
/// `.isolatedEnvironment`: the stub connection answers on the test's own task, so the servers,
/// API cache and database each test installs reach the provider without touching the globals.
@Suite(.isolatedEnvironment)
struct WidgetGaugeTimelineEntriesTests {
    @available(iOS 17, *)
    private var provider: WidgetGaugeAppIntentTimelineProvider { .init() }

    // MARK: - Gallery and failures

    /// The gallery draws the sample arc in the configured style, without a request.
    @available(iOS 17, *)
    @Test func theGalleryDrawsTheSampleWithoutAskingTheServer() async throws {
        let (server, connection) = try install { _ in .failure(widgetStubUnexpected) }
        let configuration = Self.configuration(source: .template, serverId: server.identifier.rawValue)
        configuration.gaugeType = .capacity
        configuration.showConfirmationNotification = false
        let context = WidgetTestTimelineContext(isPreview: true)

        let timeline = await provider.timeline(for: configuration, in: context)
        let entry = try #require(timeline.entries.first)
        #expect(timeline.policy == .never)
        #expect(entry.gaugeType == .capacity)
        #expect(entry.value == 0.67)
        #expect(entry.valueLabel == "67%")
        #expect(!entry.showConfirmationNotification)

        let snapshot = await provider.snapshot(for: configuration, in: context)
        #expect(snapshot.gaugeType == .capacity)
        #expect(snapshot.valueLabel == "67%")

        let placeholder = provider.placeholder(in: context)
        #expect(placeholder.gaugeType == .normal)
        #expect(placeholder.min == "0")
        #expect(placeholder.max == "100")
        #expect(connection.sent.isEmpty)
    }

    /// A gauge that can't be built falls back to the sample rather than an empty arc, and still
    /// asks to be reloaded.
    @available(iOS 17, *)
    @Test func aGaugeThatCannotBeBuiltFallsBackToTheSample() async throws {
        let (server, _) = try install { _ in .failure(widgetStubUnexpected) }
        Current.date = { Date(timeIntervalSince1970: 1_000_000) }
        let configuration = Self.configuration(source: .entity, serverId: server.identifier.rawValue)
        configuration.entity = nil

        let timeline = await provider.timeline(for: configuration, in: WidgetTestTimelineContext())
        let entry = try #require(timeline.entries.first)
        #expect(entry.valueLabel == "67%")
        #expect(timeline.policy == .after(Date(timeIntervalSince1970: 1_000_000 + 15 * 60)))

        let snapshot = await provider.snapshot(for: configuration, in: WidgetTestTimelineContext())
        #expect(snapshot.valueLabel == "67%")

        configuration.source = .complication
        configuration.complication = nil
        let complication = await provider.snapshot(for: configuration, in: WidgetTestTimelineContext())
        #expect(complication.complicationModel == nil)
        #expect(complication.valueLabel == "67%")
    }

    /// Without any server neither an entity nor a template can be read.
    @available(iOS 17, *)
    @Test func withoutAServerEverySourceFails() async throws {
        Current.servers = FakeServerManager()
        let configuration = Self.configuration(source: .template, serverId: "gone")
        await #expect(throws: WidgetGaugeDataError.noServers) {
            try await provider.entityEntry(for: {
                configuration.entity = Self.entity(serverId: "gone", entityId: "sensor.power")
                return configuration
            }())
        }
        let snapshot = await provider.snapshot(for: configuration, in: WidgetTestTimelineContext())
        #expect(snapshot.valueLabel == "67%")
    }

    // MARK: - Entity source

    /// The fill maps the state across the configured range, clamped to it, and the labels follow the
    /// gauge type.
    @available(iOS 17, *)
    @Test func anEntityGaugeFillsAcrossTheConfiguredRange() async throws {
        let (server, connection) = try install { request in
            request.type.command == "states/sensor.power"
                ? .success(HAData(value: ["state": "750", "attributes": ["unit_of_measurement": "W"]]))
                : .failure(widgetStubUnexpected)
        }
        let configuration = Self.configuration(source: .entity, serverId: server.identifier.rawValue)
        configuration.entity = Self.entity(serverId: server.identifier.rawValue, entityId: "sensor.power")
        configuration.minValue = 500
        configuration.maxValue = 1000
        configuration.runScript = true

        let timeline = await provider.timeline(for: configuration, in: WidgetTestTimelineContext())
        let entry = try #require(timeline.entries.first)
        #expect(entry.value == 0.5)
        #expect(entry.valueLabel == "750 W")
        #expect(entry.label == nil)
        #expect(entry.min == "500")
        #expect(entry.max == "1000")
        #expect(entry.runScript)

        configuration.gaugeType = .singleLabel
        configuration.maxValue = 600.5
        let single = await provider.snapshot(for: configuration, in: WidgetTestTimelineContext())
        #expect(single.value == 1)
        #expect(single.label == "Power")
        #expect(single.min == nil)
        #expect(single.max == nil)

        configuration.gaugeType = .normal
        configuration.minValue = 1000
        configuration.maxValue = 1000
        let flat = try await provider.entityEntry(for: configuration)
        #expect(flat.value == 0)

        configuration.minValue = 0
        configuration.maxValue = 0.5
        let fractional = try await provider.entityEntry(for: configuration)
        #expect(fractional.max == "0.5")
        #expect(connection.sentCommands.allSatisfy { $0 == "states/sensor.power" })
    }

    /// A picked attribute is read instead of the state.
    @available(iOS 17, *)
    @Test func anEntityGaugeReadsThePickedAttribute() async throws {
        let (server, _) = try install { request in
            request.type.command == "states/sensor.phone"
                ? .success(HAData(value: ["state": "on", "attributes": ["battery_level": 40]]))
                : .failure(widgetStubUnexpected)
        }
        let configuration = Self.configuration(source: .entity, serverId: server.identifier.rawValue)
        configuration.entity = Self.entity(serverId: server.identifier.rawValue, entityId: "sensor.phone")
        configuration.attribute = WidgetGaugeAttributeAppEntity(id: "battery_level")

        let entry = try await provider.entityEntry(for: configuration)
        #expect(entry.value == 0.4)
        #expect(entry.valueLabel?.hasPrefix("40") == true)
    }

    @available(iOS 17, *)
    @Test func anEntityWhoseStateCannotBeReadFails() async throws {
        let (server, _) = try install { _ in .failure(widgetStubUnexpected) }
        let configuration = Self.configuration(source: .entity, serverId: server.identifier.rawValue)
        configuration.entity = Self.entity(serverId: server.identifier.rawValue, entityId: "sensor.power")
        await #expect(throws: WidgetGaugeDataError.apiError) {
            try await provider.entityEntry(for: configuration)
        }
    }

    // MARK: - Template source

    /// The five templates render in one request, and a "?" stands for a slot left empty.
    @available(iOS 17, *)
    @Test func theTemplatesRenderInOneRequest() async throws {
        let responses = ResponseQueue([
            .success(.primitive("0.42|42 %|100|0|Living room")),
            .success(.primitive("0.1|?|?|?|?")),
        ])
        let (server, connection) = try install { _ in responses.next() }
        let configuration = Self.configuration(source: .template, serverId: server.identifier.rawValue)
        configuration.valueTemplate = "{{ v }}"
        configuration.valueLabelTemplate = "{{ l }}"
        configuration.maxTemplate = "{{ max }}"
        configuration.minTemplate = "{{ min }}"
        configuration.labelTemplate = "{{ name }}"

        let entry = await provider.snapshot(for: configuration, in: WidgetTestTimelineContext())
        #expect(entry.value == 0.42)
        #expect(entry.valueLabel == "42 %")
        #expect(entry.max == "100")
        #expect(entry.min == "0")
        #expect(entry.label == "Living room")

        configuration.gaugeType = .capacity
        configuration.valueTemplate = ""
        configuration.valueLabelTemplate = ""
        configuration.labelTemplate = ""
        let empty = await provider.snapshot(for: configuration, in: WidgetTestTimelineContext())
        #expect(empty.value == 0.1)
        #expect(empty.valueLabel == nil)
        #expect(empty.label == nil)
        #expect(empty.min == nil)
        #expect(empty.max == nil)

        #expect(connection.sent.map { $0.data["template"] as? String } == [
            "{{ v }}|{{ l }}|{{ max }}|{{ min }}|{{ name }}",
            "0.0|?|?|?|?",
        ])
    }

    /// A failed render, a response that isn't text and text that isn't five slots all fall back to
    /// the sample.
    @available(iOS 17, *)
    @Test func aTemplateThatDoesNotRenderFallsBackToTheSample() async throws {
        let responses = ResponseQueue([
            .failure(widgetStubUnexpected),
            .success(.dictionary(["unexpected": true])),
            .success(.primitive("0.5|only two")),
        ])
        let (server, connection) = try install { _ in responses.next() }
        let configuration = Self.configuration(source: .template, serverId: server.identifier.rawValue)
        configuration.valueTemplate = "{{ v }}"

        for _ in 0 ..< 3 {
            let entry = await provider.snapshot(for: configuration, in: WidgetTestTimelineContext())
            #expect(entry.valueLabel == "67%")
            #expect(entry.value == 0.67)
        }
        #expect(connection.sentCommands == ["template", "template", "template"])
    }

    // MARK: - Complication source

    /// A complication gauge carries the complication's own render model and reading.
    @available(iOS 17, *)
    @Test func aComplicationGaugeMirrorsTheWatchComplication() async throws {
        let (server, _) = try install { request in
            request.type.command == "states/sensor.temperature"
                ? .success(HAData(value: ["state": "21", "attributes": ["unit_of_measurement": "°C"]]))
                : .failure(widgetStubUnexpected)
        }
        try insert([
            WatchComplicationConfig(
                id: "ring",
                serverId: server.identifier.rawValue,
                widgetFamily: .circular,
                kind: .entity,
                name: "Temperature",
                entityId: "sensor.temperature"
            ),
        ])
        let configuration = Self.configuration(source: .complication, serverId: server.identifier.rawValue)
        configuration.complication = WidgetCircularComplicationAppEntity(id: "ring", name: "Temperature")
        configuration.gaugeType = .singleLabel

        let entry = await provider.snapshot(for: configuration, in: WidgetTestTimelineContext())
        let model = try #require(entry.complicationModel)
        #expect(entry.gaugeType == .singleLabel)
        #expect(entry.valueLabel == model.valueText)
        #expect(entry.valueLabel?.contains("21") == true)
        #expect(entry.value == 0)
    }

    @available(iOS 17, *)
    @Test func aTemplateComplicationRendersEachTemplateOnce() async throws {
        let (server, connection) = try install { request in
            switch request.data["template"] as? String {
            case "{{ 21 }}": .success(.primitive("21"))
            case "{{ 0.5 }}": .success(.primitive("0.5"))
            case "{{ 'red' }}": .success(.primitive("#FF0000"))
            case "{{ 'bad' }}": .success(.dictionary(["unexpected": true]))
            case "{{ min }}": .success(.primitive("0"))
            default: .failure(widgetStubUnexpected)
            }
        }
        var config = WatchComplicationConfig(
            id: "template",
            serverId: server.identifier.rawValue,
            widgetFamily: .circular,
            kind: .customTemplate,
            iconName: "thermometer",
            customTextTemplate: "{{ 21 }}",
            customGaugeTemplate: "{{ 0.5 }}",
            customGaugeColorTemplate: "{{ 'red' }}",
            customIconColorTemplate: "{{ 'red' }}",
            customTextColorTemplate: "{{ 'bad' }}"
        )
        config.setOptions(
            .init(showGauge: true, minLabelTemplate: "{{ min }}", maxLabelTemplate: "{{ max }}"),
            for: .circular
        )
        try insert([config])

        let context = try await WidgetComplicationResolver.context(id: "template", family: .circular)
        #expect(context.value == "21")
        #expect(context.fraction == 0.5)
        #expect(context.renderedTemplates["{{ min }}"] == "0")
        #expect(context.renderedTemplates["{{ max }}"] == nil)
        #expect(connection.sentCommands.allSatisfy { $0 == "template" })
    }

    @available(iOS 17, *)
    @Test func complicationsThatCannotBeResolvedSayWhy() async throws {
        let (server, _) = try install { _ in .failure(widgetStubUnexpected) }
        try insert([
            WatchComplicationConfig(id: "orphan", serverId: "gone", widgetFamily: .circular, kind: .entity),
            WatchComplicationConfig(
                id: "no-entity",
                serverId: server.identifier.rawValue,
                widgetFamily: .circular,
                kind: .entity
            ),
            WatchComplicationConfig(
                id: "offline",
                serverId: server.identifier.rawValue,
                widgetFamily: .circular,
                kind: .entity,
                entityId: "sensor.offline"
            ),
        ])

        await #expect(throws: WidgetComplicationResolver.ResolveError.noComplication) {
            try await WidgetComplicationResolver.context(id: "missing", family: .circular)
        }
        await #expect(throws: WidgetComplicationResolver.ResolveError.noServer) {
            try await WidgetComplicationResolver.context(id: "orphan", family: .circular)
        }
        await #expect(throws: WidgetComplicationResolver.ResolveError.noComplication) {
            try await WidgetComplicationResolver.context(id: "no-entity", family: .circular)
        }
        await #expect(throws: WidgetComplicationResolver.ResolveError.unavailable) {
            try await WidgetComplicationResolver.context(id: "offline", family: .circular)
        }
    }

    /// A database the complications can't be read from offers none, rather than failing.
    @available(iOS 17, *)
    @Test func complicationsThatCannotBeReadAreNotOffered() async throws {
        let database = try DatabaseQueue()
        Current.database = { database }
        #expect(WidgetComplicationResolver.configs(family: .circular).isEmpty)
        let circular = try await WidgetCircularComplicationAppEntityQuery().suggestedEntities()
        #expect(circular.sections.flatMap(\.items).isEmpty)
    }

    // MARK: - Pickers

    @available(iOS 17, *)
    @Test func thePickersOfferTheComplicationsOfTheirFamily() async throws {
        _ = try install { _ in .failure(widgetStubUnexpected) }
        try insert([
            WatchComplicationConfig(id: "c1", serverId: "s", widgetFamily: .circular, kind: .entity, name: "Ring"),
            WatchComplicationConfig(id: "r1", serverId: "s", widgetFamily: .rectangular, kind: .entity, name: "Card"),
        ])

        let circular = try await WidgetCircularComplicationAppEntityQuery().suggestedEntities()
        #expect(circular.sections.flatMap(\.items).map(\.value.id) == ["c1"])
        let circularById = try await WidgetCircularComplicationAppEntityQuery().entities(for: ["c1", "r1"])
        #expect(circularById.map(\.name) == ["Ring"])
        #expect(circularById.first.map { String(describing: $0.displayRepresentation.title) }?.isEmpty == false)

        let rectangular = try await WidgetRectangularComplicationAppEntityQuery().suggestedEntities()
        #expect(rectangular.sections.flatMap(\.items).map(\.value.id) == ["r1"])
        let rectangularById = try await WidgetRectangularComplicationAppEntityQuery().entities(for: ["r1"])
        #expect(rectangularById.map(\.name) == ["Card"])
        #expect(rectangularById.first.map { String(describing: $0.displayRepresentation.title) }?.isEmpty == false)
    }

    /// A picked entity's attributes are offered in alphabetical order; without one there are none.
    @available(iOS 17, *)
    @Test func theAttributeKeysOfAPickedEntityAreSorted() async throws {
        let (server, _) = try install { request in
            request.type.command == "states/sensor.phone"
                ? .success(HAData(value: ["state": "on", "attributes": ["zeta": 1, "alpha": 2]]))
                : .failure(widgetStubUnexpected)
        }
        let keys = await WidgetEntityAttributes.keys(
            for: Self.entity(serverId: server.identifier.rawValue, entityId: "sensor.phone")
        )
        #expect(keys == ["alpha", "zeta"])
        let none = await WidgetEntityAttributes.keys(for: nil)
        #expect(none.isEmpty)
    }

    /// Without a configured entity there are no attributes to offer, and a picked one round-trips.
    @available(iOS 17, *)
    @Test func theAttributePickerEchoesItsIdentifiers() async throws {
        let query = WidgetGaugeAttributeAppEntityQuery()
        let suggested = try await query.suggestedEntities()
        #expect(suggested.sections.flatMap(\.items).isEmpty)
        let picked = try await query.entities(for: ["battery", "temperature"])
        #expect(picked.map(\.id) == ["battery", "temperature"])
        #expect(!String(describing: picked[0].displayRepresentation.title).isEmpty)
        _ = WidgetGaugeAppIntent.parameterSummary
        #expect(!GaugeTypeAppEnum.caseDisplayRepresentations.isEmpty)
    }

    // MARK: - Helpers

    /// Registers one server whose API answers through `respond`, over a fresh in-memory database.
    private func install(
        _ respond: @escaping WidgetStubConnection.Responder
    ) throws -> (Server, WidgetStubConnection) {
        let database = try SettingsTestDatabase.make()
        Current.database = { database }
        let servers = FakeServerManager()
        let server = servers.add(identifier: .init(rawValue: "gauge-server"), serverInfo: .fake())
        Current.servers = servers
        let connection = WidgetStubConnection(respond: respond)
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        return (server, connection)
    }

    private func insert(_ configs: [WatchComplicationConfig]) throws {
        try Current.database().write { db in
            for config in configs {
                try config.insert(db)
            }
        }
    }

    @available(iOS 17, *)
    private static func configuration(source: WidgetContentSourceAppEnum, serverId: String) -> WidgetGaugeAppIntent {
        let configuration = WidgetGaugeAppIntent()
        configuration.source = source
        configuration.server = .init(identifier: .init(rawValue: serverId))
        configuration.gaugeType = .normal
        return configuration
    }

    @available(iOS 17, *)
    private static func entity(serverId: String, entityId: String) -> HAAppEntityAppIntentEntity {
        HAAppEntityAppIntentEntity(
            id: "\(serverId)-\(entityId)",
            entityId: entityId,
            serverId: serverId,
            serverName: "Fake Server",
            displayString: "Power",
            iconName: "bolt"
        )
    }

    /// Answers each request with the next canned response, then fails.
    private final class ResponseQueue: @unchecked Sendable {
        private let lock = NSLock()
        private var responses: [Result<HAData, HAError>]

        init(_ responses: [Result<HAData, HAError>]) {
            self.responses = responses
        }

        func next() -> Result<HAData, HAError> {
            lock.lock()
            defer { lock.unlock() }
            return responses.isEmpty ? .failure(widgetStubUnexpected) : responses.removeFirst()
        }
    }
}
