import Foundation
import HAAuthKit

/// Lets HAAuthKit read and write a server's tokens where the app keeps them: in the server's own
/// info, and through it in the Keychain.
struct ServerTokenStore: HATokenStore, @unchecked Sendable {
    let server: Server

    func read() -> HATokenInfo? {
        HATokenInfo(server.info.token)
    }

    /// One step, as HAAuthKit requires: `Server.update` does not let another update in between.
    func update(_ body: (inout HATokenInfo?) -> Void) {
        server.update { info in
            var token: HATokenInfo? = HATokenInfo(info.token)
            body(&token)
            // A server always carries a token, so there is nothing to store for "none".
            if let token {
                info.token = TokenInfo(token)
            }
        }
    }
}
