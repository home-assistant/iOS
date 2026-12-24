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

    private let address: ServerAddress
    private let transport: HAAuthTransport

    init(
        identifier: Identifier,
        info: ServerInfo,
        tokenStore: HATokenStore,
        address: ServerAddress? = nil,
        transport: HAAuthTransport = HAURLSessionAuthTransport()
    ) {
        let address = address ?? ServerAddress(urls: info.urls)
        let tokens = HATokenManager(
            serverURL: { address.current },
            // The redirect URI only matters to a login, which is the phone's.
            client: HAAuthClient(clientID: info.clientID, redirectURI: ""),
            store: tokenStore,
            transport: transport
        )
        self.identifier = identifier
        self.info = info
        self.address = address
        self.transport = transport
        self.tokens = tokens
        self.connection = HAKit.connection(
            configuration: HAConnectionConfiguration(
                connectionInfo: { address.current.flatMap { try? HAConnectionInfo(url: $0) } },
                fetchAuthToken: { completion in
                    Task {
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
