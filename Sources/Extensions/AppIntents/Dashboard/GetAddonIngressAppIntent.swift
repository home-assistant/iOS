import AppIntents
import Foundation
import Shared

/// Reads where an add-on's interface is served and a session that lets a web view load it, as
/// JSON with `url` and `session`. Given the session from last time, it keeps that one alive.
struct GetAddonIngressAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get add-on ingress"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    @Parameter(title: "Add-on")
    var slug: String

    /// The session from last time, empty when there is none.
    @Parameter(title: "Session")
    var session: String

    init() {}

    init(serverId: String, slug: String, session: String?) {
        self.serverId = serverId
        self.slug = slug
        self.session = session ?? ""
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        try await .result(value: AppIntentServerAPI.addonIngress(slug: slug, session: session, on: server()))
    }
}
