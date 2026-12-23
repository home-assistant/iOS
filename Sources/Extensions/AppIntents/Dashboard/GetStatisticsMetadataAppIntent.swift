import AppIntents
import Foundation
import Shared

/// Reads which of a set of entities the recorder keeps long-term statistics of, as JSON: an
/// entity it keeps none of is left out of the answer.
struct GetStatisticsMetadataAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get statistics metadata"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    @Parameter(title: "Statistic IDs")
    var statisticIds: [String]

    init() {}

    init(serverId: String, statisticIds: [String]) {
        self.serverId = serverId
        self.statisticIds = statisticIds
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        try await .result(value: AppIntentServerAPI.reply(
            to: .statisticsMetadata,
            on: server(),
            data: ["statistic_ids": statisticIds]
        ))
    }
}
