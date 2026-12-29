import Foundation
import HAAuthKit
import HAKit

/// A server the TV is signed in to: what it is called, where it is, and the connection to it.
public final class Server {
    public struct Identifier: RawRepresentable, Hashable, Codable {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }
    }

    public let identifier: Identifier
    public let info: ServerInfo
    public let tokens: HATokenManager
    /// The connection everything is asked and followed over. Whoever shows the server opens it, once
    /// ``findAddress()`` has found where the server is.
    public let connection: HAConnection

    /// Sends what is asked of the server over HTTP.
    public let http: ServerHTTP

    private let address: ServerAddress
    private let transport: HAAuthTransport

    init(
        identifier: Identifier,
        info: ServerInfo,
        tokenStore: HATokenStore,
        certificate: HAClientCertificate? = nil,
        address: ServerAddress? = nil,
        transport: HAAuthTransport? = nil
    ) {
        let http = ServerHTTP(urls: info.urls, certificate: certificate)
        let transport = transport ?? http.transport
        let address = address ?? ServerAddress(
            urls: info.urls,
            probe: ServerAddress.answers(over: http.urlSession)
        )
        // The redirect URI only matters to a login, which is the phone's.
        let api = HAAuthAPI(client: HAAuthClient(clientID: info.clientID, redirectURI: ""), transport: transport)
        let tokens = HATokenManager(
            store: tokenStore,
            refresh: { token in
                // Everyone waits for the same renewal, so one sent to an address that is of no use from
                // here would hold all of them up until it times out.
                await address.resolve()
                guard let url = address.current else {
                    throw HATokenError.serverURLUnavailable
                }
                return try await api.refresh(token, serverURL: url)
            },
            revoke: { token in
                guard let url = address.current else {
                    return
                }
                await api.revoke(refreshToken: token.refreshToken, serverURL: url)
            }
        )
        self.identifier = identifier
        self.info = info
        self.http = http
        self.address = address
        self.transport = transport
        self.tokens = tokens
        self.connection = HAKit.connection(
            configuration: HAConnectionConfiguration(
                connectionInfo: {
                    address.current.flatMap { url in
                        try? HAConnectionInfo(url: url, clientIdentity: certificate.map { value in { value.identity } })
                    }
                },
                fetchAuthToken: { completion in
                    // The connection takes the answer on the main thread only, and stops the app otherwise.
                    Task { @MainActor in
                        do {
                            let token = try await tokens.validToken()
                            completion(.success(token.accessToken))
                        } catch {
                            completion(.failure(error))
                        }
                    }
                }
            ),
            connectAutomatically: false
        )
    }

    /// Where the server answers right now.
    public var activeURL: URL? {
        address.current
    }

    /// Finds the address the server answers at, which the connection's next attempt then uses.
    public func findAddress() async {
        await address.resolve()
    }

    /// The server turned the TV's access token down before it ran out, which is what it does once the
    /// session was deleted: from the user's profile, or with a backup that was restored. A new token is
    /// asked for. When that is refused too, the session is over and
    /// ``HATokenManager/onReauthenticationRequired`` says so.
    ///
    /// - Returns: whether the TV has a token that works again.
    @discardableResult
    public func renewRejectedToken() async -> Bool {
        if let token = tokens.currentToken {
            tokens.handleAccessTokenRejected(token.accessToken)
        }
        return await (try? tokens.validToken()) != nil
    }

    /// The TV's session as it is now, apart from what the TV keeps of it: what is left to end on the
    /// server once the TV has forgotten its tokens.
    public func session() -> HATokenManager {
        HATokenManager(
            serverURL: { [address] in address.current },
            client: HAAuthClient(clientID: info.clientID, redirectURI: ""),
            store: HAInMemoryTokenStore(token: tokens.currentToken),
            transport: transport
        )
    }

    /// A request for something the server serves, signed in as the TV.
    public func signedRequest(for url: URL) async throws -> URLRequest {
        var request = URLRequest(url: url)
        let token = try await tokens.validToken()
        request.setValue("Bearer \(token.accessToken)", forHTTPHeaderField: "Authorization")
        return request
    }
}
