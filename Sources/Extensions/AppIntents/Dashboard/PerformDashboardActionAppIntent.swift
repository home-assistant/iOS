import AppIntents
import Foundation
import Shared

/// Performs an action a card, a row or a control of a dashboard is configured with.
struct PerformDashboardActionAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Perform dashboard action"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The action to perform, as `domain.service`.
    @Parameter(title: "Action")
    var action: String

    /// The action's `target` mapping, as JSON.
    @Parameter(title: "Target")
    var target: String?

    /// The action's data, as JSON.
    @Parameter(title: "Data")
    var data: String?

    init() {}

    init(serverId: String, action: String, target: String?, data: String?) {
        self.serverId = serverId
        self.action = action
        self.target = target
        self.data = data
    }

    func perform() async throws -> some IntentResult {
        let parts = action.split(separator: ".", maxSplits: 1)
        guard parts.count == 2 else {
            throw ShortcutAppIntentError(L10n.AppIntents.PerformAction.Error.invalidAction)
        }
        try await AppIntentServerAPI.performAction(
            on: server(),
            domain: String(parts[0]),
            service: String(parts[1]),
            target: Self.dictionary(fromJSON: target),
            data: Self.dictionary(fromJSON: data)
        )
        return .result()
    }

    private static func dictionary(fromJSON text: String?) throws -> [String: Any] {
        guard let text, !text.isEmpty else {
            return [:]
        }
        guard let dictionary = try JSONSerialization.jsonObject(with: Data(text.utf8)) as? [String: Any] else {
            throw ShortcutAppIntentError(L10n.AppIntents.PerformAction.Error.invalidPayload)
        }
        return dictionary
    }
}
