import AppIntents
import Foundation
import Shared

/// Reads what the statistics cards draw from the recorder: the statistics of several entities over
/// a stretch, one statistic's figures over a period, and what statistics are called and measured
/// in. Hands back the server's reply as JSON.
struct RecorderStatisticsAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Recorder statistics"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The command to send: one of the recorder's reads, by its WebSocket name.
    @Parameter(title: "Command")
    var command: String

    /// The command's fields, as JSON.
    @Parameter(title: "Data")
    var dataJSON: String

    init() {}

    init(serverId: String, command: DashboardServerCommand, dataJSON: String) {
        self.serverId = serverId
        self.command = command.rawValue
        self.dataJSON = dataJSON
    }

    /// Only the recorder's reads are sent from here, and none of them changes anything.
    static let commands: Set<DashboardServerCommand> = [
        .statistics,
        .statisticDuringPeriod,
        .statisticsMetadata,
    ]

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard let command = DashboardServerCommand(rawValue: command), Self.commands.contains(command),
              let data = dataJSON.data(using: .utf8),
              let fields = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        return try await .result(value: AppIntentServerAPI.reply(to: command, on: server(), data: fields))
    }
}
