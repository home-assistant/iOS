import AppIntents
import Foundation
import Shared

/// Reads the controls a server predicts the user reaches for at this time of day, as JSON. Only a
/// server that runs usage prediction answers.
struct GetCommonControlsAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get common controls"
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
        try await .result(value: AppIntentServerAPI.reply(to: .commonControls, on: server()))
    }
}
