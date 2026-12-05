import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// Covers listing the cameras a shortcut can pick and reading a camera back from a saved shortcut.
///
/// The availability guard sits inside the test rather than on the suite: `@Suite` cannot be applied
/// to a type marked `@available`, and the query is iOS 17.
@Suite(.sharedState)
struct IntentCameraEntityQueryTests {
    /// The server the shortcut picked isn't available to the query here, and the camera was named by
    /// a device that isn't this one, so the entity is rebuilt from the identifier rather than
    /// dropped — which is what keeps a synced shortcut showing its camera.
    @Test func rebuildsACameraFromItsIdentifier() async throws {
        guard #available(iOS 17.0, *) else { return }
        let entities = try await IntentCameraEntity.defaultQuery.entities(
            for: ["identifier-from-another-device::camera.front_door"]
        )

        #expect(entities.map(\.entityId) == ["camera.front_door"])
        #expect(entities.map(\.serverId) == ["identifier-from-another-device"])
    }

    /// The picked server's cameras are offered under its name, searchable by name or entity id, and
    /// a saved camera the server still has is read back with its current name.
    @Test func listsAndSearchesTheServersCameras() async throws {
        guard #available(iOS 17.0, *) else { return }
        let server = install()
        let serverId = server.identifier.rawValue

        let suggested = try await IntentCameraEntityQuery.cameraCollection(server: server)
        #expect(suggested.sections.count == 1)
        #expect(suggested.sections.flatMap(\.items).map(\.value.entityId) == ["camera.back_yard", "camera.front_door"])
        #expect(suggested.sections.flatMap(\.items).map(\.value.displayName) == ["Back yard", "Front door"])

        let byName = try await IntentCameraEntityQuery.cameraCollection(server: server, matching: "front")
        #expect(byName.sections.flatMap(\.items).map(\.value.entityId) == ["camera.front_door"])
        let byEntityId = try await IntentCameraEntityQuery.cameraCollection(server: server, matching: "back_yard")
        #expect(byEntityId.sections.flatMap(\.items).map(\.value.entityId) == ["camera.back_yard"])
        let everything = try await IntentCameraEntityQuery.cameraCollection(server: server, matching: "")
        #expect(everything.sections.flatMap(\.items).count == 2)

        let read = try await IntentCameraEntityQuery.entities(
            for: ["\(serverId)::camera.front_door", "\(serverId)::camera.gone"],
            server: server
        )
        #expect(read.map(\.displayName) == ["Front door", "camera.gone"])
    }

    /// Without a server there is nothing to list.
    @Test func withoutAServerNothingIsListed() async throws {
        guard #available(iOS 17.0, *) else { return }
        let query = IntentCameraEntityQuery()
        let picked = try await query.suggestedEntities()
        #expect(picked.sections.isEmpty)
        let searched = try await query.entities(matching: "front")
        #expect(searched.sections.isEmpty)
        let suggested = try await IntentCameraEntityQuery.cameraCollection(server: nil)
        #expect(suggested.sections.isEmpty)
    }

    /// One server whose connection answers `subscribe_entities` with two cameras and a light.
    ///
    /// The states cache subscribes while holding its own lock, so the answer is delivered on the main
    /// queue once the subscription call has returned, rather than from inside it.
    private func install() -> Server {
        let servers = FakeServerManager()
        let server = servers.add(identifier: .init(rawValue: "camera-server"), serverInfo: .fake())
        Current.servers = servers
        let entity: (String, String) -> [String: Any] = { state, name in
            ["s": state, "a": ["friendly_name": name], "c": "context", "lc": 0.0, "lu": 0.0]
        }
        let connection = WidgetStubConnection(
            respond: { _ in .failure(widgetStubUnexpected) },
            subscriptions: { _ in
                (.success(.empty), [.dictionary(["a": [
                    "camera.front_door": entity("idle", "Front door"),
                    "camera.back_yard": entity("streaming", "Back yard"),
                    "light.kitchen": entity("on", "Kitchen"),
                ]])])
            },
            subscriptionQueue: .main
        )
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        return server
    }
}
