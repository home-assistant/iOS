import Foundation
import HAAuthKit
import HADevicePairing

/// Turns what the phone handed over into a server the TV is signed in to.
public struct ServerSignIn: Sendable {
    /// What came of it: the server and the TV's own tokens, or what to answer the phone.
    public enum Outcome: Sendable {
        case signedIn(ServerInfo, HATokenInfo, HAClientCertificate?)
        case failed(PairingReply)
    }

    public typealias MakeHTTP = @Sendable ([URL], HAClientCertificate?) -> ServerHTTP

    private let transport: HAAuthTransport?
    private let probe: ServerAddress.Probe?
    private let makeHTTP: MakeHTTP

    /// - Parameters:
    ///   - transport: sends the token request in place of what `makeHTTP` makes.
    ///   - probe: looks for the server in place of what `makeHTTP` makes.
    public init(
        transport: HAAuthTransport? = nil,
        probe: ServerAddress.Probe? = nil,
        makeHTTP: @escaping MakeHTTP = { ServerHTTP(urls: $0, certificate: $1) }
    ) {
        self.makeHTTP = makeHTTP
        self.transport = transport
        self.probe = probe
    }

    public func signIn(with grant: PairingGrant) async -> Outcome {
        let certificate: HAClientCertificate?
        do {
            certificate = try grant.certificate
                .map { try HAClientCertificate(pkcs12: $0.pkcs12, password: $0.password) }
        } catch {
            return .failed(.certificateUnusable)
        }
        let http = makeHTTP(grant.serverURLs, certificate)
        // The code can be used once, so where to use it is settled before it is.
        let address = ServerAddress(
            urls: grant.serverURLs,
            probe: probe ?? ServerAddress.answers(over: http.urlSession)
        )
        guard await address.resolve(), let url = address.current else {
            return .failed(.serverUnreachable)
        }
        let api = HAAuthAPI(
            client: HAAuthClient(clientID: grant.clientID, redirectURI: ""),
            transport: transport ?? http.transport
        )
        do {
            let token = try await api.token(authorizationCode: grant.authorizationCode, serverURL: url)
            let info = ServerInfo(name: grant.serverName, urls: grant.serverURLs, clientID: grant.clientID)
            return .signedIn(info, token, certificate)
        } catch is HAAuthError {
            return .failed(.refused)
        } catch {
            return .failed(.serverUnreachable)
        }
    }
}
