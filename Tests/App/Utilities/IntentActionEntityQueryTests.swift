import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// Covers listing the actions a shortcut can pick and reading an action back from a saved shortcut.
///
/// The availability guard sits inside the test rather than on the suite: `@Suite` cannot be applied
/// to a type marked `@available`, and the query is iOS 17.
@Suite(.sharedState)
struct IntentActionEntityQueryTests {
    /// The server the shortcut picked isn't available to the query here, and the action was named by
    /// a device that isn't this one, so the entity is rebuilt from the identifier rather than
    /// dropped — which is what keeps a synced shortcut showing its action.
    @Test func rebuildsAnActionFromItsIdentifier() async throws {
        guard #available(iOS 17.0, *) else { return }
        let entities = try await IntentActionEntity.defaultQuery.entities(
            for: ["identifier-from-another-device::fan.turn_on"]
        )

        #expect(entities.map(\.actionId) == ["fan.turn_on"])
        #expect(entities.map(\.serverId) == ["identifier-from-another-device"])
    }

    /// The picked server's actions are offered under its name and searchable, and a saved action the
    /// server still has is read back from it.
    @Test func listsAndSearchesTheServersActions() async throws {
        guard #available(iOS 17.0, *) else { return }
        let server = install()
        let serverId = server.identifier.rawValue

        let suggested = try await withTimeout { try await IntentActionEntityQuery.actionCollection(server: server) }
        #expect(suggested.sections.count == 1)
        #expect(suggested.sections.flatMap(\.items).map(\.value.actionId) == ["light.turn_on", "scene.turn_on"])

        let matching = try await withTimeout {
            try await IntentActionEntityQuery.actionCollection(server: server, matching: "light.")
        }
        #expect(matching.sections.flatMap(\.items).map(\.value.actionId) == ["light.turn_on"])
        let everything = try await withTimeout {
            try await IntentActionEntityQuery.actionCollection(server: server, matching: "")
        }
        #expect(everything.sections.flatMap(\.items).count == 2)

        let read = try await withTimeout {
            try await IntentActionEntityQuery.entities(
                for: ["\(serverId)::scene.turn_on", "\(serverId)::fan.gone"],
                server: server
            )
        }
        #expect(read.map(\.actionId) == ["scene.turn_on", "fan.gone"])
        #expect(read.first?.serverId == serverId)
    }

    /// Without a server there is nothing to list.
    @Test func withoutAServerNothingIsListed() async throws {
        guard #available(iOS 17.0, *) else { return }
        let query = IntentActionEntityQuery()
        let picked = try await query.suggestedEntities()
        #expect(picked.sections.isEmpty)
        let searched = try await query.entities(matching: "front")
        #expect(searched.sections.isEmpty)
        let suggested = try await IntentActionEntityQuery.actionCollection(server: nil, matching: "light")
        #expect(suggested.sections.isEmpty)
    }

    /// The services request answers on the main queue, which a busy test run can hold up for a while.
    private func withTimeout<T>(_ body: () async throws -> T) async throws -> T {
        try await AppIntentServerAPI.$requestTimeout.withValue(120) {
            try await body()
        }
    }

    /// One server whose connection answers the services list, without icons or translations.
    private func install() -> Server {
        let servers = FakeServerManager()
        let server = servers.add(identifier: .init(rawValue: "action-server"), serverInfo: .fake())
        Current.servers = servers
        let connection = WidgetStubConnection { request in
            switch request.type.command {
            case "get_services":
                .success(HAData(value: [
                    "scene": ["turn_on": [String: Any]()],
                    "light": ["turn_on": ["name": "Turn on"]],
                ]))
            case "frontend/get_user_data": .success(HAData(value: ["value": ["language": ""]]))
            default: .failure(widgetStubUnexpected)
            }
        }
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        return server
    }
}
