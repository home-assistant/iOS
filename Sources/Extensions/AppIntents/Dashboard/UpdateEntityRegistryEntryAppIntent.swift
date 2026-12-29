import AppIntents
import Foundation
import Shared

/// Changes fields of one entity's entry in the server's entity registry: its name, its icon, its
/// id, its area, whether it is enabled, whether it is shown and its options, such as its favourite
/// colours. Hands back the entry as it is after the change, as JSON.
///
/// Only the fields of ``EntityRegistryEntryField`` are sent.
struct UpdateEntityRegistryEntryAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Update entity registry entry"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    @Parameter(title: "Entity ID")
    var entityId: String

    /// The fields to change and what to change them to, as a JSON object.
    @Parameter(title: "Changes")
    var changes: String

    init() {}

    init(serverId: String, entityId: String, changes: String) {
        self.serverId = serverId
        self.entityId = entityId
        self.changes = changes
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard let fields = try JSONSerialization.jsonObject(with: Data(changes.utf8)) as? [String: Any],
              EntityRegistryEntryField.allows(fields) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        return try await .result(value: AppIntentServerAPI.reply(
            to: .updateEntityRegistryEntry,
            on: server(),
            data: fields.merging(["entity_id": entityId]) { _, entityId in entityId }
        ))
    }
}
