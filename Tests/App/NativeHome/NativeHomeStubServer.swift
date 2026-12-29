import Foundation
import HAKit
@testable import HomeAssistant
@testable import Shared

/// A server the native home reads from a stub connection: every command it sends is answered at
/// once from `reply`, and a command with no reply fails as a server that refused it would.
///
/// It is installed in whichever `Current` the caller sees: an isolated one under
/// `.isolatedEnvironment`, the shared one under `.sharedState`, which puts it back afterwards.
@MainActor
struct NativeHomeStubServer {
    let server: Server
    let connection: WidgetStubConnection

    /// What a home with nothing in it answers: who the user is, what the server runs and which
    /// pages it has, with no areas or entities.
    nonisolated static func homeReply(
        isAdmin: Bool = true,
        panels: [String: Any] = builtInPanels,
        components: [String] = ["conversation", "energy"]
    ) -> (HARequest) -> HAData? {
        { request in
            switch request.type.command {
            case "get_config":
                HAData(value: ["components": components, "state": "RUNNING", "currency": "EUR"])
            case "auth/current_user":
                HAData(value: ["id": "user", "name": "Ada", "is_admin": isAdmin])
            case "config/area_registry/list", "config/floor_registry/list", "config/device_registry/list":
                HAData(value: [[String: Any]]())
            case "config/entity_registry/list_for_display":
                HAData(value: ["entities": [[String: Any]]()])
            case "get_panels":
                HAData(value: panels)
            default:
                nil
            }
        }
    }

    /// The server's own pages, by their address, as `get_panels` lists them.
    nonisolated static var builtInPanels: [String: Any] { [
        "lovelace": ["component_name": "lovelace", "url_path": "lovelace", "config": ["mode": "storage"]],
        "rooms": [
            "component_name": "lovelace",
            "url_path": "rooms",
            "title": "Rooms",
            "config": ["mode": "storage"],
        ],
        "history": ["component_name": "history", "url_path": "history"],
        "logbook": ["component_name": "logbook", "url_path": "logbook"],
        "todo": ["component_name": "todo", "url_path": "todo"],
        "calendar": ["component_name": "calendar", "url_path": "calendar"],
        "map": ["component_name": "map", "url_path": "map"],
        "media-browser": ["component_name": "media_browser", "url_path": "media-browser"],
        "profile": ["component_name": "profile", "url_path": "profile"],
        "energy": ["component_name": "energy", "url_path": "energy"],
        "config": ["component_name": "config", "url_path": "config"],
        "grafana": [
            "component_name": "iframe",
            "url_path": "grafana",
            "title": "Grafana",
            "config": ["url": "https://grafana.example"],
        ],
    ] }

    /// The shared switch follows the `Current` it is first read under. Read first on a thread of its
    /// own, which no test's isolated environment reaches, it follows the global one for the whole run.
    private static let sharedSwitch: NativeHomeState = {
        let isRead = DispatchSemaphore(value: 0)
        Thread {
            _ = NativeHomeState.shared
            isRead.signal()
        }.start()
        isRead.wait()
        return NativeHomeState.shared
    }()

    /// Installs a server answering from `reply` as `Current`'s only one.
    @discardableResult
    static func install(
        reply: @escaping (HARequest) -> HAData? = homeReply(),
        subscriptions: @escaping WidgetStubConnection.SubscriptionResponder = { _ in (nil, []) }
    ) -> NativeHomeStubServer {
        _ = sharedSwitch
        let servers = FakeServerManager()
        let server = servers.add(identifier: .init(rawValue: UUID().uuidString), serverInfo: .fake())
        Current.servers = servers
        let connection = WidgetStubConnection(
            respond: { request in reply(request).map { .success($0) } ?? .failure(widgetStubUnexpected) },
            subscriptions: subscriptions
        )
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        return NativeHomeStubServer(server: server, connection: connection)
    }

    /// The native home of the server, with everything it is drawn from read.
    func loadedViewModel() async -> NativeHomeViewModel {
        let viewModel = NativeHomeViewModel(server: server)
        await viewModel.reload()
        return viewModel
    }

    /// The commands sent so far whose name is `command`.
    func sent(_ command: String) -> [HARequest] {
        connection.sent.filter { $0.type.command == command }
    }
}
