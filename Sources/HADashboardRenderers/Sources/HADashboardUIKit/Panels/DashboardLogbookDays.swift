import SwiftUI

/// The list of the activity page: what happened, newest first, under the day it happened on. The
/// app's side of the frontend's `ha-logbook` in its panel. A row is what ``LogbookRow`` makes of
/// an entry; tapping it is the caller's.
public struct DashboardLogbookDays: View {
    @EnvironmentObject private var context: DashboardContext

    private let events: [HADashboardValue]
    private let now: Date
    private let onOpen: (HADashboardValue) -> Void
    /// The rows, worked out once for what was read rather than again each time the states move.
    @State private var cachedDays: [HALogbookListDay]?

    /// - Parameters:
    ///   - events: the server's logbook entries, newest first.
    ///   - onOpen: a row was tapped, with its entry.
    public init(events: [HADashboardValue], now: Date, onOpen: @escaping (HADashboardValue) -> Void) {
        self.events = events
        self.now = now
        self.onOpen = onOpen
    }

    public var body: some View {
        HALogbookList(days: cachedDays ?? days) { entry in
            if let index = Int(entry.id), events.indices.contains(index) {
                onOpen(events[index])
            }
        }
        .onAppear {
            cachedDays = days
        }
        .onChange(of: now) { _ in
            cachedDays = days
        }
        // `now` moves when the reading is asked for, and the reading comes after it.
        .onChange(of: events) { _ in
            cachedDays = days
        }
    }

    /// The entries as the list draws them, under the day each happened on.
    private var days: [HALogbookListDay] {
        context.logbookDays(of: events, now: now)
    }
}

#Preview {
    let now = Date()
    ScrollView {
        DashboardLogbookDays(
            events: [
                [
                    "entity_id": "light.kitchen",
                    "state": "on",
                    "when": .number(now.addingTimeInterval(-600).timeIntervalSince1970),
                ],
                [
                    "entity_id": "lock.front_door",
                    "state": "unlocked",
                    "when": .number(now.addingTimeInterval(-90000).timeIntervalSince1970),
                ],
            ],
            now: now
        ) { _ in }
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
