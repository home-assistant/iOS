import Foundation
import HAAuthKit
import HADevicePairing

/// Turns what the phone handed over into a server the TV is signed in to.
public struct ServerSignIn: Sendable {
    /// What came of it: the server and the TV's own tokens, or what to answer the phone.
    public enum Outcome: Sendable {
        case signedIn(ServerInfo, HATokenInfo)
        case failed(PairingReply)
    }

    private let transport: HAAuthTransport
    private let probe: ServerAddress.Probe

    public init(
        transport: HAAuthTransport = HAURLSessionAuthTransport(),
        probe: @escaping ServerAddress.Probe = ServerAddress.answers
    ) {
        self.transport = transport
        self.probe = probe
    }

    public func signIn(with grant: PairingGrant) async -> Outcome {
        // The code can be used once, so where to use it is settled before it is.
        let address = ServerAddress(urls: grant.serverURLs, probe: probe)
        guard await address.resolve(), let url = address.current else {
            return .failed(.serverUnreachable)
        }
        let api = HAAuthAPI(
            client: HAAuthClient(clientID: grant.clientID, redirectURI: ""),
            transport: transport
        )
        do {
            let token = try await api.token(authorizationCode: grant.authorizationCode, serverURL: url)
            let info = ServerInfo(name: grant.serverName, urls: grant.serverURLs, clientID: grant.clientID)
            return .signedIn(info, token)
        } catch is HAAuthError {
            return .failed(.refused)
        } catch {
            return .failed(.serverUnreachable)
        }
    }
}
