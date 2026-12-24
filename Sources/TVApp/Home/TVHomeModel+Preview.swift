import Foundation
import Shared

extension TVHomeModel {
    /// A home whose server is nowhere, for previews. Nothing of it is kept.
    static let preview: TVHomeModel = {
        let servers = ServerManager(
            defaults: UserDefaults(suiteName: "preview") ?? .standard,
            makeTokenStore: { _ in HAInMemoryTokenStore() }
        )
        let server = servers.add(
            ServerInfo(name: "Home", urls: [], clientID: "preview"),
            token: HATokenInfo(accessToken: "", refreshToken: "", expiration: .distantFuture)
        )
        servers.remove(server)
        return TVHomeModel(server: server)
    }()
}
