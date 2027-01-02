import Foundation

/// How the watch-widget extension reaches a server to fetch complication values by itself, on its own
/// WidgetKit budget, without linking the heavy networking stack (Alamofire/HAKit/PromiseKit).
///
/// The WatchApp writes this to the shared app group whenever it refreshes complications; `WatchWidgets`
/// reads it in its timeline provider. It holds no tokens: those are read from the Keychain, see
/// `WatchWidgetSessionStore`.
public struct WatchWidgetServerConnection: Codable, Equatable, Sendable {
    /// Matches `WatchComplicationConfig.serverId`.
    public let serverId: String
    /// The server's currently reachable base URL (already resolved for internal/cloud/external).
    public let baseURL: URL
    /// Keychain label of the mTLS client identity, or nil when the server doesn't use a client cert.
    public let clientCertLabel: String?
    /// Raw `SecTrustCopyExceptions` blobs for self-signed / pinned server trust (empty when none).
    public let trustExceptions: [Data]

    public init(serverId: String, baseURL: URL, clientCertLabel: String?, trustExceptions: [Data]) {
        self.serverId = serverId
        self.baseURL = baseURL
        self.clientCertLabel = clientCertLabel
        self.trustExceptions = trustExceptions
    }

    /// The OAuth `client_id` to present when refreshing a token, matching the value used during
    /// onboarding and by every token request (`HAAuthClient.homeAssistant(isDebug:)` in Shared).
    public static func clientID(isDebug: Bool) -> String {
        isDebug ? "https://home-assistant.io/iOS/dev-auth" : "https://home-assistant.io/iOS"
    }

    /// App-group `UserDefaults` key the connections are stored under.
    public static let defaultsKey = "watchWidgetServerConnections"
    /// Where they were stored together with a copy of the tokens, before those were read from the Keychain.
    public static let legacyDefaultsKey = "watchWidgetServerCredentials"

    /// Persist the connections of all servers to the shared app group. Best-effort.
    public static func write(_ connections: [WatchWidgetServerConnection], to defaults: UserDefaults?) {
        guard let defaults, let data = try? JSONEncoder().encode(connections) else { return }
        defaults.set(data, forKey: defaultsKey)
        defaults.removeObject(forKey: legacyDefaultsKey)
    }

    /// Read the stored connections from the shared app group (empty when absent/undecodable). What an older
    /// version stored is taken over without its tokens, by whichever of the app and the widget is first.
    public static func read(from defaults: UserDefaults?) -> [WatchWidgetServerConnection] {
        guard let defaults else { return [] }
        if let data = defaults.data(forKey: defaultsKey) {
            return (try? JSONDecoder().decode([WatchWidgetServerConnection].self, from: data)) ?? []
        }
        guard let data = defaults.data(forKey: legacyDefaultsKey) else { return [] }
        let connections = (try? JSONDecoder().decode([WatchWidgetServerConnection].self, from: data)) ?? []
        write(connections, to: defaults)
        return connections
    }
}
