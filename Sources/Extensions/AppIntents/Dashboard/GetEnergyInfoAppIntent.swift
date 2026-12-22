import AppIntents
import Foundation
import Shared

/// Reads what the energy integration adds to the preferences, as JSON: the cost sensor core keeps
/// for each source priced by an entity or a number, and the integrations that forecast solar.
struct GetEnergyInfoAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get energy info"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    init() {}

    init(serverId: String) {
        self.serverId = serverId
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        try await .result(value: AppIntentServerAPI.reply(to: .energyInfo, on: server()))
    }
}
