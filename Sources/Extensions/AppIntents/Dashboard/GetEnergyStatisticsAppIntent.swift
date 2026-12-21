import AppIntents
import Foundation
import Shared

/// Reads how much a set of statistics grew over a stretch, part by part, as JSON: what the energy
/// dashboard draws. Energy is asked for in kWh, as the frontend asks for it.
struct GetEnergyStatisticsAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get energy statistics"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    @Parameter(title: "Statistic IDs")
    var statisticIds: [String]

    @Parameter(title: "Start")
    var start: Date

    @Parameter(title: "End")
    var end: Date

    /// `hour`, `day`, `week` or `month`.
    @Parameter(title: "Period")
    var period: String

    init() {}

    init(serverId: String, statisticIds: [String], start: Date, end: Date, period: String) {
        self.serverId = serverId
        self.statisticIds = statisticIds
        self.start = start
        self.end = end
        self.period = period
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let formatter = ISO8601DateFormatter()
        return try await .result(value: AppIntentServerAPI.reply(
            to: .statistics,
            on: server(),
            data: [
                "start_time": formatter.string(from: start),
                "end_time": formatter.string(from: end),
                "statistic_ids": statisticIds,
                "period": period,
                "types": ["change"],
                "units": ["energy": "kWh"],
            ]
        ))
    }
}
