import Foundation
import GRDB
import HAKit
import OHHTTPStubs
import OHHTTPStubsSwift
@testable import Shared
import SharedTesting
import Testing

/// `HACalendarsModel` refreshing from `/states` over a connection that answers each request as it is
/// sent, and reading events through the REST API (stubbed with OHHTTPStubs, which is process-wide),
/// falling back to cached events.
@Suite(.sharedState)
struct HACalendarsModelRefreshTests {
    private static let host = "a6-calendar.example.com"

    /// The answer the connection gives every request (`nil`: the request fails); a test changes it
    /// between refreshes.
    private final class Answer: @unchecked Sendable {
        private let lock = NSLock()
        private var value: HAData?

        var current: HAData? {
            get { lock.lock(); defer { lock.unlock() }; return value }
            set { lock.lock(); value = newValue; lock.unlock() }
        }
    }

    private final class Flag: @unchecked Sendable {
        private let lock = NSLock()
        private var value = false

        var isSet: Bool {
            get { lock.lock(); defer { lock.unlock() }; return value }
            set { lock.lock(); value = newValue; lock.unlock() }
        }
    }

    private final class Fixture {
        let servers = FakeServerManager()
        let server: Server
        let answer = Answer()
        let registryAnswer = Answer()
        let registryNeverAnswers = Flag()
        let connection: RespondingHAConnection
        let database: DatabaseQueue
        private let previousServers = Current.servers
        private let previousDatabase = Current.database
        private let previousApis = Current.cachedApis

        init() throws {
            self.server = servers.add(
                identifier: .init(rawValue: "calendar-server"),
                serverInfo: with(ServerInfo.fake()) {
                    $0.connection.set(
                        address: URL(string: "http://\(HACalendarsModelRefreshTests.host):8123")!,
                        for: .external
                    )
                }
            )
            Current.servers = servers
            let answer = answer, registryAnswer = registryAnswer, registryNeverAnswers = registryNeverAnswers
            self.connection = RespondingHAConnection { request in
                let isRegistry = request.type.command == "config/entity_registry/get_entries"
                if isRegistry, registryNeverAnswers.isSet { return nil }
                let response = isRegistry ? registryAnswer.current : answer.current
                return response.map { .success($0) } ?? .failure(.internal(debugDescription: "offline"))
            }
            let api = HomeAssistantAPI(server: server)
            api.connection = connection
            Current.cachedApis[server.identifier] = api
            database = try DatabaseQueue()
            for table in DatabaseQueue.tables() {
                try table.createIfNeeded(database: database)
            }
            let database = database
            Current.database = { database }
        }

        func restore() {
            Current.servers = previousServers
            Current.database = previousDatabase
            Current.cachedApis = previousApis
        }

        func calendars() throws -> [HACalendar] {
            try database.read { db in try HACalendar.order(Column("sortOrder")).fetchAll(db) }
        }
    }

    private func entity(_ id: String, state: String = "off") -> [String: Any] {
        [
            "entity_id": id,
            "state": state,
            "last_changed": "2026-01-01T00:00:00.000000+00:00",
            "last_updated": "2026-01-01T00:00:00.000000+00:00",
            "attributes": ["friendly_name": id.uppercased()],
            "context": ["id": "c", "user_id": NSNull(), "parent_id": NSNull()],
        ]
    }

    private func refresh(
        _ model: HACalendarsModel,
        _ fixture: Fixture,
        answer: HAData?
    ) async -> Bool {
        fixture.answer.current = answer
        return await model.refresh(server: fixture.server)
    }

    @Test func refreshStoresTheCalendarsFromStates() async throws {
        let fixture = try Fixture()
        defer { fixture.restore() }
        let model = HACalendarsModel()

        let refreshed = await refresh(model, fixture, answer: .array([
            .dictionary(entity("calendar.b")),
            .dictionary(entity("calendar.a", state: "on")),
            .dictionary(entity("calendar.gone", state: "unavailable")),
            .dictionary(entity("sensor.other")),
        ]))
        #expect(refreshed)
        // swiftformat:disable:next hoistTry
        #expect(try fixture.calendars().map(\.entityId) == ["calendar.a", "calendar.b"])

        let failed = await refresh(model, fixture, answer: nil)
        #expect(!failed)
        // swiftformat:disable:next hoistTry
        #expect(try fixture.calendars().count == 2)
    }

    @Test func calendarsTakeTheColorSetInTheRegistryAndOtherwiseThePalette() async throws {
        let fixture = try Fixture()
        defer { fixture.restore() }
        let model = HACalendarsModel()
        let states: HAData = .array([
            .dictionary(entity("calendar.family")),
            .dictionary(entity("calendar.school")),
            .dictionary(entity("calendar.work")),
        ])

        fixture.registryAnswer.current = .dictionary([
            "calendar.family": ["options": ["calendar": ["color": "red"]]],
            "calendar.school": ["options": [String: Any]()],
            "calendar.work": ["options": ["calendar": ["color": "#1E88E5"]]],
        ])
        let refreshed = await refresh(model, fixture, answer: states)
        #expect(refreshed)
        // swiftformat:disable:next hoistTry
        #expect(try fixture.calendars().map(\.backgroundColor) == [
            "#f44336",
            HACalendar.defaultColor(at: 1),
            "#1e88e5",
        ])
        #expect(fixture.connection.sentData.contains { data in
            (data["entity_ids"] as? [String]) == ["calendar.family", "calendar.school", "calendar.work"]
        })

        fixture.registryAnswer.current = nil
        let refreshedWithoutColors = await refresh(model, fixture, answer: states)
        #expect(refreshedWithoutColors)
        // swiftformat:disable:next hoistTry
        #expect(try fixture.calendars().map(\.backgroundColor) == [
            "#f44336",
            HACalendar.defaultColor(at: 1),
            "#1e88e5",
        ])
    }

    @Test func aFailedColorRequestRecomputesPaletteColorsForTheNewOrder() async throws {
        let fixture = try Fixture()
        defer { fixture.restore() }
        let model = HACalendarsModel()

        fixture.registryAnswer.current = .dictionary([
            "calendar.b": ["options": [String: Any]()],
            "calendar.c": ["options": ["calendar": ["color": "#1e88e5"]]],
        ])
        _ = await refresh(model, fixture, answer: .array([
            .dictionary(entity("calendar.b")),
            .dictionary(entity("calendar.c")),
        ]))

        fixture.registryAnswer.current = nil
        let refreshed = await refresh(model, fixture, answer: .array([
            .dictionary(entity("calendar.a")),
            .dictionary(entity("calendar.b")),
            .dictionary(entity("calendar.c")),
        ]))

        #expect(refreshed)
        // swiftformat:disable:next hoistTry
        #expect(try fixture.calendars().map(\.backgroundColor) == [
            HACalendar.defaultColor(at: 0),
            HACalendar.defaultColor(at: 1),
            "#1e88e5",
        ])
    }

    @Test func anUnansweredColorRequestTimesOutAndKeepsTheStoredColors() async throws {
        let fixture = try Fixture()
        defer { fixture.restore() }
        let previousTimeout = HomeAssistantAPI.commandTimeout
        HomeAssistantAPI.commandTimeout = 0.05
        defer { HomeAssistantAPI.commandTimeout = previousTimeout }
        let model = HACalendarsModel()
        let states: HAData = .array([.dictionary(entity("calendar.family"))])

        fixture.registryAnswer.current = .dictionary([
            "calendar.family": ["options": ["calendar": ["color": "red"]]],
        ])
        _ = await refresh(model, fixture, answer: states)

        fixture.registryNeverAnswers.isSet = true
        let cancellationsBefore = fixture.connection.cancellations
        let refreshed = await refresh(model, fixture, answer: states)

        #expect(refreshed)
        #expect(fixture.connection.cancellations == cancellationsBefore + 1)
        // swiftformat:disable:next hoistTry
        #expect(try fixture.calendars().map(\.backgroundColor) == ["#f44336"])
    }

    @Test func noCalendarsSendsNoColorRequest() async throws {
        let fixture = try Fixture()
        defer { fixture.restore() }

        let refreshed = await refresh(HACalendarsModel(), fixture, answer: .array([
            .dictionary(entity("sensor.other")),
        ]))

        #expect(refreshed)
        #expect(!fixture.connection.sentCommands.contains("config/entity_registry/get_entries"))
        // swiftformat:disable:next hoistTry
        #expect(try fixture.calendars().isEmpty)
    }

    @Test func aServerWithoutAnAPIKeepsTheStoredColors() async throws {
        let fixture = try Fixture()
        defer { fixture.restore() }
        let server = Server.fake { info in
            info.connection.set(address: nil, for: .external)
            info.connection.set(address: nil, for: .internal)
        }
        let serverId = server.identifier.rawValue
        try await fixture.database.write { db in
            try HACalendar(
                id: ServerEntity.uniqueId(serverId: serverId, entityId: "calendar.a"),
                serverId: serverId,
                entityId: "calendar.a",
                name: "A",
                backgroundColor: "#123456",
                supportedFeatures: 0,
                sortOrder: 0
            ).insert(db)
        }

        try await HACalendarsModel().updateModel(
            [HAEntity(data: .dictionary(entity("calendar.a"))), HAEntity(data: .dictionary(entity("calendar.b")))],
            server: server
        )

        // swiftformat:disable:next hoistTry
        #expect(try fixture.calendars().map(\.backgroundColor) == ["#123456", HACalendar.defaultColor(at: 1)])
    }

    @Test func eventsComeFromTheServerAndFallBackToTheCache() async throws {
        let fixture = try Fixture()
        defer { fixture.restore() }
        let model = HACalendarsModel()
        let calendar = HACalendar(
            id: "calendar-server-calendar.a",
            serverId: fixture.server.identifier.rawValue,
            entityId: "calendar.a",
            name: "A",
            backgroundColor: "#ffffff",
            supportedFeatures: 0,
            sortOrder: 0
        )
        let start = Date(timeIntervalSince1970: 1_780_000_000)
        let end = start.addingTimeInterval(7 * 86400)

        let descriptor = stub(condition: isHost(Self.host) && isPath("/api/calendars/calendar.a")) { _ in
            HTTPStubsResponse(jsonObject: [[
                "summary": "Dentist",
                "start": ["dateTime": "2026-06-01T10:00:00+00:00"],
                "end": ["dateTime": "2026-06-01T11:00:00+00:00"],
                "uid": "event-1",
            ]], statusCode: 200, headers: ["Content-Type": "application/json"])
        }
        let live = await model.events(for: calendar, start: start, end: end)
        HTTPStubs.removeStub(descriptor)
        #expect(live.map(\.summary) == ["Dentist"])

        let failing = stub(condition: isHost(Self.host) && isPath("/api/calendars/calendar.a")) { _ in
            HTTPStubsResponse(data: Data(), statusCode: 500, headers: nil)
        }
        let cached = await model.events(for: calendar, start: start, end: end)
        HTTPStubs.removeStub(failing)
        #expect(cached.map(\.summary) == ["Dentist"])

        let orphan = HACalendar(
            id: "x",
            serverId: "unknown-server",
            entityId: "calendar.x",
            name: "X",
            backgroundColor: "#000000",
            supportedFeatures: 0,
            sortOrder: 0
        )
        let orphanEvents = await model.events(for: orphan, start: start, end: end)
        #expect(orphanEvents.isEmpty)
    }

    @Test func aServerWithoutAURLCannotBeRefreshed() async {
        let server = Server.fake { info in
            info.connection.set(address: nil, for: .external)
            info.connection.set(address: nil, for: .internal)
        }

        let refreshed = await HACalendarsModel().refresh(server: server)

        #expect(refreshed == false)
    }

    @Test func theAPIReadsOneCalendarsEvents() async throws {
        let fixture = try Fixture()
        defer { fixture.restore() }
        let start = Date(timeIntervalSince1970: 1_780_000_000)
        let descriptor = stub(condition: isHost(Self.host) && isPath("/api/calendars/calendar.b")) { _ in
            HTTPStubsResponse(jsonObject: [[
                "summary": "Standup",
                "start": ["dateTime": "2026-06-01T09:00:00+00:00"],
                "end": ["dateTime": "2026-06-01T09:15:00+00:00"],
            ]], statusCode: 200, headers: ["Content-Type": "application/json"])
        }
        defer { HTTPStubs.removeStub(descriptor) }
        let api = HomeAssistantAPI(server: fixture.server)

        let events = try await api.calendarEvents(
            entityId: "calendar.b",
            start: start,
            end: start.addingTimeInterval(86400)
        )

        #expect(events.map(\.summary) == ["Standup"])
    }
}
