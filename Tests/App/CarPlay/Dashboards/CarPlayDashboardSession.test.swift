import Foundation
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What the car's dashboards are drawn from: read of the server, kept in step with it, and kept for
/// the next drive.
///
/// `.sharedState`: installs a server in `Current` and writes the dashboards' cache file.
@Suite(.sharedState)
@MainActor
struct CarPlayDashboardSessionTests {
    private let home = CarPlayDashboardPage.home(viewPath: "overview")
    private let rooms = CarPlayDashboardPage.dashboard(urlPath: "rooms", viewPath: nil)

    private func withSession(
        installsAPI: Bool = true,
        _ configure: (NativeHomeServerStub) -> Void = { _ in },
        _ body: (NativeHomeServerStub, CarPlayDashboardSession) async throws -> Void
    ) async throws {
        let stub = NativeHomeServerStub(installsAPI: installsAPI)
        configure(stub)
        let session = CarPlayDashboardSession(server: stub.server, retryDelay: .milliseconds(100))
        defer {
            session.stop()
            NativeHomeCache.remove(serverId: stub.server.identifier.rawValue)
        }
        try await body(stub, session)
    }

    private func start(_ stub: NativeHomeServerStub, _ session: CarPlayDashboardSession) async throws {
        session.start()
        let isFollowing = await carPlayEventually {
            stub.connection.subscribedCommands.contains("subscribe_entities")
        }
        try #require(isFollowing)
        stub.sendStates()
        let isReady = await carPlayEventually {
            session.status(of: home) == .ready && session.context.states.state("light.kitchen") == "on"
        }
        try #require(isReady)
    }

    private func event(_ type: NativeHomeServerEvent) -> HAData {
        HAData(value: [
            "event_type": type.rawValue,
            "time_fired": "2026-12-23T10:00:00.000000+00:00",
            "data": [String: Any](),
            "origin": "LOCAL",
            "context": ["id": "event"],
        ])
    }

    @Test func theHomeIsReadAndItsPagesOpen() async throws {
        try await withSession { stub, session in
            #expect(session.status(of: home) == .loading)
            #expect(session.sections(of: home).isEmpty)
            try await start(stub, session)

            let hasArea = await carPlayEventually {
                session.sections(of: home).flatMap(\.items).contains { $0.title == "Kitchen" }
            }
            #expect(hasArea)
            #expect(session.title(of: .home(viewPath: "areas-kitchen")) == "Kitchen")
            #expect(session.status(of: .home(viewPath: "nowhere")) == .notSupported)
            #expect(session.title(of: .home(viewPath: "light")) == session.context.strings.home.label(for: .light))
            #expect(session.views(of: home).isEmpty)
            #expect(session.isDashboard("rooms"))
            #expect(!session.isDashboard("energy"))

            // Starting while it already follows the server does nothing.
            let sent = stub.connection.sent.count
            session.start()
            #expect(stub.connection.sent.count == sent)
        }
    }

    @Test func aDashboardIsReadWhenAPageOfItIsAskedFor() async throws {
        try await withSession { stub, session in
            // Asked for before the server has answered, and only once.
            session.prepare(rooms)
            session.prepare(rooms)
            #expect(session.status(of: rooms) == .loading)
            try await start(stub, session)

            let isReady = await carPlayEventually { session.status(of: rooms) == .ready }
            #expect(isReady)
            #expect(session.title(of: rooms) == "Main")
            // The subview is only reached from another view.
            #expect(session.views(of: rooms).map(\.id) == ["main", "second"])
            #expect(session.viewId(of: rooms) == "main")
            #expect(session.sections(of: rooms).flatMap(\.items).map(\.entityId) == ["light.kitchen"])
            #expect(session.title(of: .dashboard(urlPath: "files", viewPath: nil)) == "Files")

            // Asked for once the server is known, it is read at once. One that is generated in a way
            // the app has no port of can't be shown.
            let strategic = CarPlayDashboardPage.dashboard(urlPath: "strategic", viewPath: nil)
            session.prepare(strategic)
            let isAnswered = await carPlayEventually { session.status(of: strategic) == .notSupported }
            #expect(isAnswered)
            #expect(session.views(of: strategic).isEmpty)
        }
    }

    @Test func changesOnTheServerAreReadAgain() async throws {
        try await withSession { stub, session in
            session.prepare(rooms)
            try await start(stub, session)
            let isReady = await carPlayEventually { session.status(of: rooms) == .ready }
            #expect(isReady)

            stub.dashboards["rooms"] = HAData(value: ["title": "Renamed", "views": [["title": "New", "cards": []]]])
            stub.connection.emit(event(.dashboardUpdated), to: "subscribe_events")
            let isRenamed = await carPlayEventually { session.title(of: rooms) == "New" }
            #expect(isRenamed)

            stub.replies["config/area_registry/list"] = HAData(value: [
                ["area_id": "kitchen", "name": "Cuisine", "floor_id": "ground", "aliases": [], "labels": []],
            ])
            stub.connection.emit(event(.areaRegistryUpdated), to: "subscribe_events")
            let isTranslated = await carPlayEventually {
                session.title(of: .home(viewPath: "areas-kitchen")) == "Cuisine"
            }
            #expect(isTranslated)

            // A new entity is listed where it belongs.
            stub.sendStates(NativeHomeServerStub.defaultStates.merging([
                "light.new": ["s": "on", "a": ["friendly_name": "New"], "c": "c", "lc": 1_700_000_000.0],
            ]) { current, _ in current })
            let isListed = await carPlayEventually { session.context.hass.states["light.new"] != nil }
            #expect(isListed)

            // The favorites of the home changed.
            stub.connection.emit(
                HAData(value: ["value": ["favorite_entities": ["light.kitchen"]]]),
                to: "frontend/subscribe_system_data"
            )
            let hasFavorite = await carPlayEventually {
                session.sections(of: home).flatMap(\.items).contains { $0.entityId == "light.kitchen" }
            }
            #expect(hasFavorite)
        }
    }

    @Test func theHomeShowsOnlyItsFirstFavorites() async throws {
        try await withSession { stub, session in
            try await start(stub, session)
            let favorites = (1 ... 6).map { "light.favorite_\($0)" }
            stub.sendStates(NativeHomeServerStub.defaultStates.merging(favorites.map { entityId in
                (entityId, ["s": "on", "a": ["friendly_name": entityId], "c": "c", "lc": 1_700_000_000.0])
            }) { current, _ in current })
            stub.connection.emit(
                HAData(value: ["value": ["favorite_entities": favorites]]),
                to: "frontend/subscribe_system_data"
            )
            let title = session.context.strings.home.favorites
            let shown = Array(favorites.prefix(CarPlayDashboardContentBuilder.maximumFavorites))
            let isCutShort = await carPlayEventually {
                session.sections(of: home).first { $0.title == title }?.items.compactMap(\.entityId) == shown
            }
            #expect(isCutShort)
        }
    }

    @Test func aServerThatCannotBeReadIsAskedAgain() async throws {
        try await withSession({ $0.failing = ["config/area_registry/list"] }) { stub, session in
            session.start()
            let hasAsked = await carPlayEventually {
                stub.connection.sentCommands.filter { $0 == "config/area_registry/list" }.count > 1
            }
            #expect(hasAsked)
            #expect(session.status(of: home) == .loading)

            stub.failing = []
            let isReady = await carPlayEventually { session.status(of: home) == .ready }
            #expect(isReady)
        }
    }

    @Test func aServerStillStartingIsWaitedFor() async throws {
        let running = NativeHomeServerStub.defaultReplies["get_config"]
        try await withSession({
            $0.replies["get_config"] = HAData(value: ["components": ["light"], "state": "STARTING"])
        }) { stub, session in
            session.start()
            let hasAsked = await carPlayEventually {
                stub.connection.sentCommands.filter { $0 == "get_config" }.count > 1
            }
            #expect(hasAsked)
            #expect(session.status(of: home) == .loading)

            stub.replies["get_config"] = running
            let isReady = await carPlayEventually { session.status(of: home) == .ready }
            #expect(isReady)
        }
    }

    @Test func aServerWithoutAnAddressIsWaitedFor() async throws {
        try await withSession(installsAPI: false, { _ in }) { stub, session in
            session.start()
            try await Task.sleep(for: .milliseconds(200))
            #expect(stub.connection.sent.isEmpty)

            stub.installAPI()
            let isReady = await carPlayEventually { session.status(of: home) == .ready }
            #expect(isReady)
        }
    }

    @Test func whatWasReadIsShownOnTheNextDriveBeforeTheServerAnswers() async throws {
        try await withSession { stub, session in
            session.prepare(rooms)
            try await start(stub, session)
            let isReady = await carPlayEventually { session.status(of: rooms) == .ready }
            #expect(isReady)
            session.stop()
            let serverId = stub.server.identifier.rawValue
            let isSaved = await carPlayEventually { NativeHomeCache.load(serverId: serverId) != nil }
            #expect(isSaved)

            stub.failing = ["config/area_registry/list"]
            let next = CarPlayDashboardSession(server: stub.server, retryDelay: .seconds(60))
            defer { next.stop() }
            next.start()
            let isRestored = await carPlayEventually { next.status(of: rooms) == .ready }
            #expect(isRestored)
            #expect(next.status(of: .home(viewPath: "nowhere")) == .loading)
            #expect(next.context.states.state("light.kitchen") == "on")
        }
    }

    @Test func actionsAreSentToTheServer() async throws {
        try await withSession { stub, session in
            try await start(stub, session)
            try await session.performMainAction(entityId: "light.kitchen")
            try await session.perform(HADashboardServiceCall(domain: "script", service: "leave"))
            #expect(stub.connection.sentCommands.filter { $0 == "call_service" }.count == 2)
        }
    }

    /// A tap in the car runs an automation; it never enables or disables it.
    @Test func anAutomationIsTriggered() async throws {
        try await withSession { stub, session in
            try await start(stub, session)
            stub.sendStates(["automation.arrival": [
                "s": "off", "a": ["friendly_name": "Arrival"], "c": "c", "lc": 1_700_000_000.0,
            ]])
            let isKnown = await carPlayEventually { session.context.states.state("automation.arrival") == "off" }
            try #require(isKnown)
            try await session.performMainAction(entityId: "automation.arrival")
            let services = stub.connection.sent.filter { $0.type.command == "call_service" }
                .compactMap { $0.data["service"] as? String }
            #expect(services == ["trigger"])
        }
    }

    @Test func theServersOwnIconsAreUsedOnceTheyArrive() async throws {
        let icons = NativeHomeIconsStub(fetched: ["light": ["_": EntityComponentIcon(
            defaultIcon: "mdi:lamp",
            state: nil,
            range: nil
        )]])
        Current.entityComponentIcons = { icons }
        try await withSession { stub, session in
            session.prepare(rooms)
            try await start(stub, session)
            let isUsed = await carPlayEventually {
                session.sections(of: rooms).flatMap(\.items).first?.icon == .lampIcon
            }
            #expect(isUsed)
        }
    }

    @Test func aDashboardEditedBetweenDrivesIsReadAgain() async throws {
        try await withSession { stub, session in
            session.prepare(rooms)
            try await start(stub, session)
            let isReady = await carPlayEventually { session.status(of: rooms) == .ready }
            #expect(isReady)

            session.stop()
            stub.dashboards["rooms"] = HAData(value: ["views": [["title": "New", "cards": []]]])
            session.start()
            let isRenamed = await carPlayEventually { session.title(of: rooms) == "New" }
            #expect(isRenamed)
        }
    }

    @Test func aDashboardThatCannotBeReadWithoutAConnectionStaysAndIsReadLater() async throws {
        try await withSession { stub, session in
            session.prepare(rooms)
            try await start(stub, session)
            let isReady = await carPlayEventually { session.status(of: rooms) == .ready }
            #expect(isReady)

            let reads = { stub.connection.sentCommands.filter { $0 == "lovelace/config" }.count }
            let before = reads()
            stub.failing = ["lovelace/config"]
            stub.connection.state = .disconnected(reason: .disconnected)
            stub.connection.emit(event(.dashboardUpdated), to: "subscribe_events")
            let isRetried = await carPlayEventually { reads() > before + 1 }
            #expect(isRetried)
            #expect(session.title(of: rooms) == "Main")

            // Another change meanwhile replaces the read that is waiting.
            stub.connection.emit(event(.dashboardUpdated), to: "subscribe_events")
            stub.dashboards["rooms"] = HAData(value: ["views": [["title": "New", "cards": []]]])
            stub.failing = []
            let isRenamed = await carPlayEventually { session.title(of: rooms) == "New" }
            #expect(isRenamed)
        }
    }

    @Test func aDashboardTheServerCouldNotGiveIsAskedForWithTheNextReload() async throws {
        try await withSession { stub, session in
            session.prepare(.dashboard(urlPath: "files", viewPath: nil))
            try await start(stub, session)
            let files = CarPlayDashboardPage.dashboard(urlPath: "files", viewPath: nil)
            let isAnswered = await carPlayEventually { session.status(of: files) == .notSupported }
            #expect(isAnswered)

            stub.dashboards["files"] = HAData(value: ["views": [["title": "Written", "cards": []]]])
            stub.connection.emit(event(.panelsUpdated), to: "subscribe_events")
            let isRead = await carPlayEventually { session.title(of: files) == "Written" }
            #expect(isRead)
        }
    }
}
