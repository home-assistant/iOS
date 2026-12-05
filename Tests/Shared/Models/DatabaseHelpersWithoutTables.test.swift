import Foundation
import GRDB
@testable import Shared
import SharedTesting
import Testing

/// The `Current.database()`-backed helpers against a database that has none of their tables, the
/// state an extension or a failed migration leaves behind: reads fall back to an empty answer,
/// writes are logged and dropped, and a failure that loses data is recorded as a client event.
@Suite(.isolatedEnvironment)
struct DatabaseHelpersWithoutTablesTests {
    private final class Events: @unchecked Sendable {
        private let lock = NSLock()
        private var recorded: [ClientEvent] = []
        var all: [ClientEvent] { lock.lock(); defer { lock.unlock() }; return recorded }
        func append(_ event: ClientEvent) { lock.lock(); recorded.append(event); lock.unlock() }
    }

    private let events = Events()

    init() throws {
        let database = try DatabaseQueue()
        Current.database = { database }
        let events = events
        Current.clientEventStore = MockClientEventStore { events.append($0) }
    }

    @Test func allowedTagsReadAsEmptyAndWritesAreDropped() {
        AllowedTag.add("tag")
        AllowedTag.delete("tag")
        AllowedTag.clearAll()
        #expect(!AllowedTag.contains("tag"))
        #expect(AllowedTag.all().isEmpty)
    }

    @Test func focusNamesAndSiriExposureWritesAreDropped() {
        let focus = FocusName(id: "focus", name: "Work")
        focus.save()
        focus.delete()
        #expect(FocusName.all().isEmpty)

        SiriServerExposure.setExposed(false, serverId: "server")
        SiriServerExposure.delete(serverId: "server")
        #expect(SiriServerExposure.isExposed(serverId: "server"))
    }

    @Test func calendarsReadAsMissingAndAFailedReplaceIsRecorded() async {
        #expect(HACalendar.get(id: "server-calendar.work") == nil)

        let saved = await HACalendar.replaceAll([
            HACalendar(
                id: "server-calendar.work",
                serverId: "server",
                entityId: "calendar.work",
                name: "Work",
                backgroundColor: "#000000",
                supportedFeatures: 0,
                sortOrder: 0
            ),
        ], serverId: "server")

        #expect(!saved)
        #expect(events.all.map(\.type) == [.database])
    }

    @Test func calendarEventsReadAsEmptyAndWritesAreDropped() async {
        let start = Date(timeIntervalSince1970: 0)
        let end = start.addingTimeInterval(86400)
        await HACalendarEventRecord.replace(
            [],
            serverId: "server",
            calendarEntityId: "calendar.work",
            start: start,
            end: end
        )
        let cached = await HACalendarEventRecord.events(
            serverId: "server",
            calendarEntityId: "calendar.work",
            start: start,
            end: end
        )
        #expect(cached.isEmpty)
    }

    @Test func appEntitiesReadAsMissing() {
        #expect(HAAppEntity.entity(uniqueId: "unique") == nil)
        #expect(HAAppEntity.entity(id: "light.kitchen", serverId: "server") == nil)
        #expect(throws: (any Error).self) { try HAAppEntity.config(include: [.all]) }
    }

    @Test func appLabsWritesAreDropped() {
        let store = AppLabsStore()
        store.setEnabled(true, featureId: "feature")
        #expect(!store.isEnabled(featureId: "feature"))
    }

    /// Without area and device tables the index still searches what it was given.
    @Test func fuzzySearchIndexFallsBackToEntityNames() {
        let entity = HAAppEntity(
            id: "server-light.kitchen",
            entityId: "light.kitchen",
            serverId: "server",
            domain: "light",
            name: "Kitchen",
            icon: nil,
            rawDeviceClass: nil
        )
        let index = EntityFuzzySearchIndex(entities: [entity], serverId: "server")
        #expect(index.search("kitchen").map(\.entityId) == ["light.kitchen"])
    }
}
