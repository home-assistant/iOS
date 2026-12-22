import AppIntents
import Foundation
import Shared

/// Reads how a server's energy dashboard is set up, as JSON. Only a server that runs the energy
/// integration answers.
struct GetEnergyPreferencesAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get energy preferences"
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
        try await .result(value: AppIntentServerAPI.reply(to: .energyPreferences, on: server()))
    }
}
