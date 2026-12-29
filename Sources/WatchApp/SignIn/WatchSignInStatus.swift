import Foundation
import Shared

/// How the watch is signed in to each of its servers, for the screens that ask for it to be.
final class WatchSignInStatus: ObservableObject {
    static let shared = WatchSignInStatus()

    @Published private(set) var servers: [Server] = []
    @Published private(set) var states: [Identifier<Server>: WatchSignInState] = [:]
    /// Nobody has to be reminded of a server that the watch doesn't show.
    @Published private var hiddenServerIds: Set<String> = []
    private var settingsToken: NSObjectProtocol?

    init() {
        self.hiddenServerIds = WatchServerSettings.hiddenServerIds()
        Current.servers.add(observer: self)
        self.settingsToken = NotificationCenter.default.addObserver(
            forName: WatchServerSettings.didChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.hiddenServerIds = WatchServerSettings.hiddenServerIds()
        }
        reload()
    }

    deinit {
        settingsToken.map(NotificationCenter.default.removeObserver)
    }

    /// Whether the app is of any use: with no server signed in to it only offers to sign in.
    var isUsable: Bool {
        states.values.contains { [.own, .iPhone].contains($0) }
    }

    var isComplete: Bool {
        !servers.isEmpty && states.values.allSatisfy { $0 == .own }
    }

    /// The servers to remind the person of. One they signed out of, or never signed in to, is their choice.
    var pending: [Server] {
        servers.filter { [.iPhone, .ended].contains(state(of: $0)) && !isHidden($0) }
    }

    var ended: [Server] {
        servers.filter { state(of: $0) == .ended && !isHidden($0) }
    }

    private func isHidden(_ server: Server) -> Bool {
        hiddenServerIds.contains(server.identifier.rawValue)
    }

    func isSignedIn(toServerWithID id: String) -> Bool {
        states[Identifier<Server>(rawValue: id)].map { [.own, .iPhone].contains($0) } ?? false
    }

    func state(of server: Server) -> WatchSignInState {
        states[server.identifier] ?? .signedOut
    }

    private func reload() {
        let servers = Current.servers.all
        let states = Dictionary(uniqueKeysWithValues: servers.map { ($0.identifier, $0.info.watchSignIn) })
        // Tokens are refreshed all the time, which is no reason to draw anything again.
        guard servers != self.servers || states != self.states else { return }
        let hasNewlyEnded = states.contains { $0.value == .ended && self.states[$0.key] == .own }
        self.servers = servers
        self.states = states
        if hasNewlyEnded {
            SignInReminder(interval: .day).reset()
        }
        // The complications have a copy of each session, which is of no use once it ended or was replaced.
        WatchWidgetComplicationSnapshotStore.updateCredentials()
        // The iPhone lists how the watch is signed in.
        HomeAssistantAPI.syncWatchContext()
    }
}

extension WatchSignInStatus: ServerObserver {
    func serversDidChange(_ serverManager: ServerManager) {
        reload()
    }
}
