import AppIntents
import Foundation
import Shared

/// Reads the configuration of one of a server's dashboards, as JSON. A dashboard the frontend
/// generates on its own has none, and the intent fails.
struct GetDashboardConfigurationAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get dashboard configuration"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The first component of the dashboard's address. `nil` is the dashboard with no address of its own.
    @Parameter(title: "Dashboard")
    var urlPath: String?

    init() {}

    init(serverId: String, urlPath: String?) {
        self.serverId = serverId
        self.urlPath = urlPath
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        try await .result(value: AppIntentServerAPI.reply(
            to: .dashboardConfiguration,
            on: server(),
            data: ["url_path": urlPath ?? NSNull(), "force": false]
        ))
    }
}
