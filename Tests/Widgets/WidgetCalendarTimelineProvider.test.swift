@testable import HomeAssistant

import Foundation
import GRDB
import HAKit
@testable import Shared
import SharedTesting
import Testing
import WidgetKit

/// The calendar widget's timeline: the calendars it merges, the moments its list changes, and when
/// it reloads — plus the picker that offers the stored calendars per server.
///
/// `.isolatedEnvironment`: the database, clock and calendars model are installed per test, and the
/// events are read in child tasks that inherit the test's environment.
@Suite(.isolatedEnvironment)
struct WidgetCalendarTimelineProviderTests {
    @available(iOS 17, *)
    private var provider: WidgetCalendarAppIntentTimelineProvider { .init() }

    // MARK: - Picker

    @available(iOS 17, *)
    @Test func thePickerGroupsTheCalendarsByServer() async throws {
        let servers = FakeServerManager()
        _ = servers.add(identifier: .init(rawValue: "a"), serverInfo: .fake())
        Current.servers = servers
        try install(calendars: [
            Self.calendar("work", serverId: "a", order: 0, name: "Work"),
            Self.calendar("chores", serverId: "a", order: 1, name: "Chores"),
            Self.calendar("family", serverId: "orphan", order: 0, name: "Family"),
        ], events: [:])
        let query = WidgetCalendarAppEntityQuery()

        let suggested = try await query.suggestedEntities()
        #expect(suggested.sections.count == 2)
        #expect(suggested.sections.flatMap(\.items).map(\.value.id) == ["work", "chores", "family"])

        let byName = try await query.entities(matching: "fam")
        #expect(byName.sections.flatMap(\.items).map(\.value.id) == ["family"])
        let byEntity = try await query.entities(matching: "calendar.chores")
        #expect(byEntity.sections.flatMap(\.items).map(\.value.id) == ["chores"])

        let byId = try await query.entities(for: ["work", "missing"])
        #expect(byId.map(\.name) == ["Work"])
        #expect(!String(describing: byId[0].displayRepresentation.title).isEmpty)
        _ = WidgetCalendarAppIntent.parameterSummary
    }

    // MARK: - Gallery

    /// The gallery shows the sample schedule without reading the configured calendars, and only the
    /// small family hides the calendar names.
    @available(iOS 17, *)
    @Test func theGalleryShowsTheSampleSchedule() async throws {
        try install(calendars: [Self.calendar("work", serverId: "a", order: 0)], events: [:])
        let preview = WidgetTestTimelineContext(family: .systemLarge, isPreview: true)

        let timeline = await provider.timeline(for: Self.configuration(selecting: ["work"]), in: preview)
        let entry = try #require(timeline.entries.first)
        #expect(timeline.policy == .never)
        #expect(timeline.entries.count == 1)
        #expect(entry.calendarCount == 3)
        #expect(entry.showsCalendarName)
        #expect(entry.serverId == WidgetCalendarPreviewSample.previewServerId)
        #expect(!entry.events.isEmpty)
        #expect(entry.events.count <= WidgetFamilySizes.calendarSize(for: .systemLarge))

        let snapshot = await provider.snapshot(for: Self.configuration(selecting: ["work"]), in: preview)
        #expect(snapshot.serverId == WidgetCalendarPreviewSample.previewServerId)

        let small = provider.placeholder(in: WidgetTestTimelineContext(family: .systemSmall))
        #expect(!small.showsCalendarName)
        #expect(small.events.count <= WidgetFamilySizes.calendarSize(for: .systemSmall))
    }

    // MARK: - Timeline

    /// The selected calendars are merged into one list, and a calendar that is not selected stays
    /// out of it.
    @available(iOS 17, *)
    @Test func theSelectedCalendarsAreMerged() async throws {
        try install(calendars: [
            Self.calendar("work", serverId: "a", order: 0),
            Self.calendar("chores", serverId: "a", order: 1),
            Self.calendar("family", serverId: "a", order: 2),
        ], events: [
            "work": [Self.event("Standup", startingIn: 3600, lasting: 1800)],
            "chores": [Self.event("Laundry", startingIn: 600, lasting: 600)],
            "family": [Self.event("Dinner", startingIn: 7200, lasting: 3600)],
        ])

        let entry = await provider.snapshot(
            for: Self.configuration(selecting: ["work", "chores"]),
            in: WidgetTestTimelineContext(family: .systemLarge)
        )
        #expect(entry.date == Self.now)
        #expect(entry.events.map(\.summary) == ["Laundry", "Standup"])
        #expect(entry.calendarCount == 2)
        #expect(entry.showsCalendarName)
        #expect(entry.serverId == "a")
    }

    /// Selecting nothing shows every stored calendar.
    @available(iOS 17, *)
    @Test func selectingNothingShowsEveryCalendar() async throws {
        try install(calendars: [
            Self.calendar("work", serverId: "a", order: 0),
            Self.calendar("family", serverId: "a", order: 1),
        ], events: [
            "work": [Self.event("Standup", startingIn: 3600, lasting: 1800)],
            "family": [Self.event("Dinner", startingIn: 7200, lasting: 3600)],
        ])

        let entry = await provider.snapshot(
            for: Self.configuration(selecting: []),
            in: WidgetTestTimelineContext(family: .systemLarge)
        )
        #expect(entry.calendarCount == 2)
        #expect(Set(entry.events.map(\.summary)) == ["Standup", "Dinner"])
    }

    /// One entry for now, one for every moment an event ends, and one at midnight; the widget reloads
    /// within the hour.
    @available(iOS 17, *)
    @Test func theTimelineChangesWheneverAnEventEnds() async throws {
        try install(calendars: [Self.calendar("work", serverId: "a", order: 0)], events: [
            "work": [
                Self.event("Standup", startingIn: 600, lasting: 600),
                Self.event("Review", startingIn: 1800, lasting: 1200),
                Self.event("Earlier", startingIn: -7200, lasting: 3600),
            ],
        ])

        let timeline = await provider.timeline(
            for: Self.configuration(selecting: ["work"]),
            in: WidgetTestTimelineContext(family: .systemLarge)
        )
        #expect(timeline.entries.map(\.date) == [
            Self.now,
            Self.now.addingTimeInterval(1200),
            Self.now.addingTimeInterval(3000),
            Self.nextDay,
        ])
        #expect(timeline.entries.map { $0.events.map(\.summary) } == [
            ["Standup", "Review"],
            ["Review"],
            [],
            [],
        ])
        #expect(timeline.entries.allSatisfy { $0.calendarCount == 1 && $0.serverId == "a" })
        #expect(timeline.policy == .after(Self.now.addingTimeInterval(3600)))
    }

    /// A day busy enough to fill every entry reloads when the last one is due, so the widget never
    /// keeps listing events that have ended.
    @available(iOS 17, *)
    @Test func aBusyDayReloadsWhenItsEntriesRunOut() async throws {
        try install(calendars: [Self.calendar("work", serverId: "a", order: 0)], events: [
            "work": (1 ... 20).map { Self.event("Slot \($0)", startingIn: 0, lasting: TimeInterval($0) * 60) },
        ])

        let timeline = await provider.timeline(
            for: Self.configuration(selecting: ["work"]),
            in: WidgetTestTimelineContext(family: .systemMedium)
        )
        #expect(timeline.entries.count == 12)
        #expect(timeline.policy == .after(Self.now.addingTimeInterval(11 * 60)))
        #expect(timeline.entries.first?.events.count == WidgetFamilySizes.calendarSize(for: .systemMedium))
    }

    /// Without any calendar the widget still turns over at midnight.
    @available(iOS 17, *)
    @Test func anEmptyCalendarStillTurnsOverAtMidnight() async throws {
        try install(calendars: [], events: [:])

        let timeline = await provider.timeline(
            for: Self.configuration(selecting: ["missing"]),
            in: WidgetTestTimelineContext()
        )
        #expect(timeline.entries.map(\.date) == [Self.now, Self.nextDay])
        #expect(timeline.entries.flatMap(\.events).isEmpty)
        #expect(timeline.entries.map(\.calendarCount) == [0, 0])
        #expect(timeline.entries.allSatisfy { $0.serverId == nil })
        #expect(timeline.policy == .after(Self.now.addingTimeInterval(3600)))
    }

    // MARK: - Helpers

    /// A fixed mid-morning, so the next midnight is always further away than any test event.
    private static let now: Date = {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return today.addingTimeInterval(9 * 3600)
    }()

    private static var nextDay: Date {
        Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: now)) ?? now
    }

    private func install(calendars: [HACalendar], events: [String: [HACalendarEvent]]) throws {
        let database = try SettingsTestDatabase.make()
        try database.write { db in
            for calendar in calendars {
                try calendar.insert(db)
            }
        }
        Current.database = { database }
        Current.date = { Self.now }
        let model = StubCalendarsModel(events: events)
        Current.calendarsModel = { model }
    }

    private static func calendar(_ id: String, serverId: String, order: Int, name: String? = nil) -> HACalendar {
        HACalendar(
            id: id,
            serverId: serverId,
            entityId: "calendar.\(id)",
            name: name ?? id.capitalized,
            backgroundColor: "#03A9F4",
            supportedFeatures: 0,
            sortOrder: order
        )
    }

    private static func event(
        _ summary: String,
        startingIn offset: TimeInterval,
        lasting: TimeInterval
    ) -> HACalendarEvent {
        HACalendarEvent(
            summary: summary,
            start: now.addingTimeInterval(offset),
            end: now.addingTimeInterval(offset + lasting),
            isAllDay: false
        )
    }

    @available(iOS 17, *)
    private static func configuration(selecting ids: [String]) -> WidgetCalendarAppIntent {
        let configuration = WidgetCalendarAppIntent()
        configuration.calendars = ids.map { WidgetCalendarAppEntity(
            id: $0,
            entityId: "calendar.\($0)",
            serverId: "a",
            name: $0
        ) }
        configuration.showsCalendarName = true
        return configuration
    }

    private final class StubCalendarsModel: HACalendarsModelProtocol, @unchecked Sendable {
        private let events: [String: [HACalendarEvent]]

        init(events: [String: [HACalendarEvent]]) {
            self.events = events
        }

        func updateModel(_ entities: [HAEntity], server: Server) async {}

        func refresh(server: Server) async -> Bool { true }

        func events(for calendar: HACalendar, start: Date, end: Date) async -> [HACalendarEvent] {
            events[calendar.id] ?? []
        }
    }
}
