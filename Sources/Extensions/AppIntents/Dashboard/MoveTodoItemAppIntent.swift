import AppIntents
import Foundation
import Shared

/// Moves an item of a to-do list after another one, or to the top, as dragging it on the to-do
/// page does. Hands back the server's reply as JSON.
struct MoveTodoItemAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Move to-do item"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    @Parameter(title: "Entity ID")
    var entityId: String

    @Parameter(title: "Item")
    var uid: String

    /// The item it goes after; none for the top of the list.
    @Parameter(title: "Previous item")
    var previousUid: String?

    init() {}

    init(serverId: String, entityId: String, uid: String, previousUid: String?) {
        self.serverId = serverId
        self.entityId = entityId
        self.uid = uid
        self.previousUid = previousUid
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        var data: [String: Any] = ["entity_id": entityId, "uid": uid]
        data["previous_uid"] = previousUid
        return try await .result(value: AppIntentServerAPI.reply(to: .moveTodoItem, on: server(), data: data))
    }
}
