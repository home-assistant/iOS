import AppIntents
import Foundation
import Shared

/// Ignores a device an integration discovered, as the integrations page's Ignore does: the
/// integration stops offering it. Hands back the server's reply as JSON.
struct IgnoreConfigFlowAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Ignore discovered device"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The config flow the device waits in.
    @Parameter(title: "Flow ID")
    var flowId: String

    /// What the ignored entry is called.
    @Parameter(title: "Title")
    var deviceTitle: String

    init() {}

    init(serverId: String, flowId: String, title: String) {
        self.serverId = serverId
        self.flowId = flowId
        self.deviceTitle = title
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        try await .result(value: AppIntentServerAPI.reply(
            to: .ignoreConfigFlow,
            on: server(),
            data: ["flow_id": flowId, "title": deviceTitle]
        ))
    }
}
