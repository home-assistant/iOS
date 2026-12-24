import Foundation
import HAKit
import Shared

/// What a dashboard's cards read of their server: the past of an entity, its statistics, and the lists,
/// timers and calendars they follow. It is shared by every app that draws a dashboard, so it only knows
/// what they all have.
@MainActor
struct DashboardCardClient {
    let serverId: String
    /// The connection to follow things on. `nil` while there is none.
    let connection: () -> HAConnection?

    /// Every state an entity was in over the last hours, with when it entered each, oldest first.
    func stateHistory(of entityId: String, hours: Int) async -> [DashboardHistoryPoint] {
        let start = Date().addingTimeInterval(-Double(max(hours, 1)) * 3600)
        let reply = try? await GetEntityHistoryAppIntent(serverId: serverId, entityId: entityId, hours: hours)
            .perform().value
        return (HADashboardValue(jsonText: reply)?[entityId]?.arrayValue ?? []).compactMap { entry in
            guard let state = entry["s"]?.stringValue, let changed = entry["lu"]?.doubleValue else {
                return nil
            }
            // The first entry is the state the period opened in, which began before it.
            return DashboardHistoryPoint(date: max(Date(timeIntervalSince1970: changed), start), state: state)
        }
    }

    /// What a set of entities did over the last hours, newest first.
    func logbook(of entityIds: [String], hours: Int) async -> [HADashboardValue] {
        guard !entityIds.isEmpty else {
            return []
        }
        let reply = try? await GetLogbookAppIntent(serverId: serverId, entityIds: entityIds, hours: hours)
            .perform().value
        return (HADashboardValue(jsonText: reply)?.arrayValue ?? []).reversed()
    }

    /// Sends one of the recorder's reads, and hands back its reply. `nil` when the server could
    /// not be asked.
    private func recorder(_ command: DashboardServerCommand, _ message: [String: HADashboardValue]) async
        -> HADashboardValue? {
        do {
            let reply = try await RecorderStatisticsAppIntent(
                serverId: serverId,
                command: command,
                dataJSON: HADashboardValue.object(message).jsonText ?? "{}"
            ).perform().value
            return HADashboardValue(jsonText: reply)
        } catch {
            Current.Log.error("Dashboard: \(command.rawValue) failed: \(error)")
            return nil
        }
    }

    /// The statistics a `statistics-graph` card draws, by statistic, oldest first.
    func statisticsDuringPeriod(_ request: DashboardStatisticsRequest) async -> [String: [DashboardStatisticsPoint]]? {
        guard let reply = await recorder(.statistics, request.message) else {
            return nil
        }
        return (reply.objectValue ?? [:]).mapValues { ($0.arrayValue ?? []).compactMap(DashboardStatisticsPoint.init) }
    }

    /// The figures a `statistic` card shows, by their names.
    func statisticDuringPeriod(_ request: DashboardStatisticRequest) async -> [String: Double]? {
        guard let reply = await recorder(.statisticDuringPeriod, request.message) else {
            return nil
        }
        return (reply.objectValue ?? [:]).compactMapValues(\.doubleValue)
    }

    /// What some statistics are called and measured in, by statistic.
    func statisticsMetadata(_ statisticIds: [String]) async -> [String: DashboardStatisticMetadata] {
        guard !statisticIds.isEmpty,
              let reply = await recorder(
                  .statisticsMetadata,
                  ["statistic_ids": .array(statisticIds.map { .string($0) })]
              ) else {
            return [:]
        }
        return Dictionary(
            (reply.arrayValue ?? []).compactMap(DashboardStatisticMetadata.init).map { ($0.statisticId, $0) },
            uniquingKeysWith: { first, _ in first }
        )
    }

    /// Follows a to-do list's items for as long as the stream is read.
    func todoItems(of entityId: String) -> AsyncStream<[HADashboardValue]> {
        AsyncStream { continuation in
            guard let connection = connection() else {
                continuation.finish()
                return
            }
            let token = DashboardServerConnection(connection: connection).subscribe(
                to: .todoItems,
                data: ["entity_id": entityId],
                failed: { error in
                    Current.Log.error("Dashboard: following a to-do list failed: \(error)")
                    continuation.finish()
                }
            ) { message in
                continuation.yield(message["items"]?.arrayValue ?? [])
            }
            continuation.onTermination = { _ in
                token.cancel()
            }
        }
    }

    /// Follows a timer list's timers for as long as the stream is read: every timer after each
    /// message, the first one all of them and each after it one timer that changed.
    func timerListTimers(of entityId: String) -> AsyncStream<[HADashboardValue]> {
        AsyncStream { continuation in
            guard let connection = connection() else {
                continuation.finish()
                return
            }
            var timers: [HADashboardValue] = []
            let token = DashboardServerConnection(connection: connection).subscribe(
                to: .timerListItems,
                data: ["entity_id": entityId],
                failed: { error in
                    Current.Log.error("Dashboard: following a timer list failed: \(error)")
                    continuation.finish()
                }
            ) { message in
                timers = TimerListMessage.applying(message, to: timers)
                continuation.yield(timers)
            }
            continuation.onTermination = { _ in
                token.cancel()
            }
        }
    }

    /// Follows a calendar's events over a stretch for as long as the stream is read.
    func calendarEvents(of entityId: String, from start: Date, to end: Date) -> AsyncStream<[HADashboardValue]> {
        AsyncStream { continuation in
            guard let connection = connection() else {
                continuation.finish()
                return
            }
            let formatter = ISO8601DateFormatter()
            let token = DashboardServerConnection(connection: connection).subscribe(
                to: .calendarEvents,
                data: [
                    "entity_id": entityId,
                    "start": formatter.string(from: start),
                    "end": formatter.string(from: end),
                ],
                failed: { error in
                    Current.Log.error("Dashboard: following a calendar failed: \(error)")
                    continuation.finish()
                }
            ) { message in
                continuation.yield(message["events"]?.arrayValue ?? [])
            }
            continuation.onTermination = { _ in
                token.cancel()
            }
        }
    }
}
