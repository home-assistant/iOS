import AppIntents
import Foundation
import Shared

/// Reads the statistics of a set of entities over the last hours, five minutes at a time, as
/// JSON: what the frontend draws a sensor's history from in its details.
struct GetStatisticsAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get statistics"
    static var isDiscoverable: Bool = false

    /// The stretch each figure covers, and the figures asked for: the frontend's `statTypes`.
    private static let period = "5minute"
    private static let types = ["state", "min", "mean", "max"]

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    @Parameter(title: "Statistic IDs")
    var statisticIds: [String]

    /// How far back to read.
    @Parameter(title: "Hours")
    var hours: Int

    init() {}

    init(serverId: String, statisticIds: [String], hours: Int) {
        self.serverId = serverId
        self.statisticIds = statisticIds
        self.hours = hours
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let start = Date().addingTimeInterval(-Double(max(hours, 1)) * 3600)
        return try await .result(value: AppIntentServerAPI.reply(
            to: .statistics,
            on: server(),
            data: [
                "start_time": ISO8601DateFormatter().string(from: start),
                "statistic_ids": statisticIds,
                "period": Self.period,
                "types": Self.types,
            ]
        ))
    }
}
