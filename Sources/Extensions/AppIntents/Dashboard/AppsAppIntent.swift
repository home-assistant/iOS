import AppIntents
import Foundation
import Shared

/// Reads what the Apps pages show of the Supervisor's apps, or asks the Supervisor to do what they
/// offer: install, start, stop, restart, rebuild and uninstall an app, change one of its settings or its
/// protection mode, save its options, ports and audio devices, look for updates, add and remove a
/// repository or a container registry's login. Hands back the Supervisor's reply as JSON.
///
/// Everything goes through the server's `supervisor/api` command, to an endpoint of
/// ``AppsSupervisorEndpoint`` and no other, with that endpoint's method and fields.
struct AppsAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Apps"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The fields of the `supervisor/api` message, as JSON: `endpoint`, `method`, and `data` and
    /// `timeout` when the call has them.
    @Parameter(title: "Data")
    var dataJSON: String

    init() {}

    init(serverId: String, dataJSON: String) {
        self.serverId = serverId
        self.dataJSON = dataJSON
    }

    /// The one command sent from here.
    static let command = DashboardServerCommand.supervisorAPI

    /// How long the app waits for a call that the Supervisor may take its time over (an app's
    /// image pulled before it starts, the store reloaded).
    static let longTimeout: TimeInterval = 600

    /// The fields a call is sent with and how long its reply is waited for. A call the pages do
    /// not make is refused: another endpoint or method, a slug that is not one, other data.
    static func request(dataJSON: String) throws -> (fields: [String: Any], timeout: TimeInterval?) {
        guard let data = dataJSON.data(using: .utf8),
              let fields = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              AppsSupervisorEndpoint.allows(fields: fields),
              let path = fields[AppsSupervisorEndpoint.Field.endpoint.rawValue] as? String,
              let (endpoint, _) = AppsSupervisorEndpoint.endpoint(path: path) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        return (fields, endpoint.waitsWithoutLimit ? longTimeout : nil)
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        let request = try Self.request(dataJSON: dataJSON)
        return try await .result(value: AppIntentServerAPI.reply(
            to: Self.command,
            on: server(),
            data: request.fields,
            timeout: request.timeout
        ))
    }
}
