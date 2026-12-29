import Alamofire
import Foundation
import HAAuthKit
@preconcurrency import PromiseKit

/// The token endpoint of one server, reached the way the app reaches that server: at its active URL,
/// trusting what the user trusted and presenting its client certificate. The requests themselves and
/// the reading of their answers are HAAuthKit's.
public class AuthenticationAPI {
    public typealias AuthenticationError = HAAuthError

    let server: Server
    public let session: Session

    public init(server: Server) {
        self.server = server
        // Use custom delegate that supports client certificates (mTLS). Required on watchOS too:
        // token refresh is a REST call, and an mTLS server rejects it without the client cert.
        self.session = Session(
            delegate: ClientCertificateSessionDelegate(server: server),
            serverTrustManager: CustomServerTrustManager(server: server)
        )
    }

    // MARK: - Async

    /// A new access token for the session `tokenInfo` belongs to. A refusal is thrown as the token
    /// endpoint gave it (`AuthenticationError`), which is what `HATokenManager` reads.
    func refreshedToken(for tokenInfo: TokenInfo) async throws -> TokenInfo {
        let endpoint = try endpoint()
        return try await TokenInfo(endpoint.api.refresh(HATokenInfo(tokenInfo), serverURL: endpoint.url))
    }

    /// A session of this device's own, from the authorization code a login on another one ended with.
    func token(authorizationCode: String) async throws -> TokenInfo {
        let endpoint = try endpoint()
        return try await TokenInfo(endpoint.api.token(
            authorizationCode: authorizationCode,
            serverURL: endpoint.url
        ))
    }

    /// Asks the server to end the session `tokenInfo` belongs to.
    func revoke(_ tokenInfo: TokenInfo) async throws {
        let endpoint = try endpoint()
        try await endpoint.api.revoke(refreshToken: tokenInfo.refreshToken, serverURL: endpoint.url)
    }

    /// Exchanges the authorization code a login ended with, before there is a `Server` to ask.
    static func token(
        authorizationCode: String,
        baseURL: URL,
        exceptions: SecurityExceptions,
        clientCertificate: ClientCertificate? = nil
    ) async throws -> TokenInfo {
        let session: Session

        #if !os(watchOS)
        if let clientCert = clientCertificate {
            // Create a session delegate that handles client certificate challenges
            let delegate = OnboardingClientCertificateDelegate(certificate: clientCert)
            session = Session(
                delegate: delegate,
                serverTrustManager: CustomServerTrustManager(exceptions: exceptions)
            )
        } else {
            session = Session(serverTrustManager: CustomServerTrustManager(exceptions: exceptions))
        }
        #else
        session = Session(serverTrustManager: CustomServerTrustManager(exceptions: exceptions))
        #endif

        // The transport holds the session, which keeps it around until the exchange is done.
        return try await TokenInfo(api(session: session).token(
            authorizationCode: authorizationCode,
            serverURL: baseURL
        ))
    }

    // MARK: - For the callers that predate async

    public func revokeToken(tokenInfo: TokenInfo) -> Promise<Bool> {
        Self.promise { [self] in
            try await revoke(tokenInfo)
            return true
        }
    }

    public static func fetchToken(
        authorizationCode: String,
        baseURL: URL,
        exceptions: SecurityExceptions,
        clientCertificate: ClientCertificate? = nil
    ) -> Promise<TokenInfo> {
        promise {
            try await token(
                authorizationCode: authorizationCode,
                baseURL: baseURL,
                exceptions: exceptions,
                clientCertificate: clientCertificate
            )
        }
    }

    /// Runs `body` as a promise that reports the token endpoint's answers the way this class always
    /// has, see `alamofireError(for:)`.
    private static func promise<Value>(_ body: @escaping () async throws -> Value) -> Promise<Value> {
        Promise { seal in
            Task {
                do {
                    try await seal.fulfill(body())
                } catch {
                    seal.reject(alamofireError(for: error))
                }
            }
        }
    }

    /// Like HAKit's connectionInfo closure, evaluated against cached network information: websocket
    /// auth waits on token refresh, so this must stay off the async network-info path, which can hang
    /// mid-flight (the cache is refreshed on connectivity changes).
    private func activeURL() throws -> URL {
        guard let activeURL = server.activeURLUsingLastKnownNetworkState() else {
            throw ServerConnectionError.noActiveURL(server.info.name)
        }
        return activeURL
    }

    /// The token endpoint's answers as the errors this class has always reported them with: the
    /// refusal wrapped in the Alamofire error of a failed validation, which is what callers, logs and
    /// the onboarding error screen know. `authenticationAPIError` reads the refusal back out.
    static func alamofireError(for error: Error) -> Error {
        guard let authenticationError = error as? AuthenticationError else {
            return error
        }

        switch authenticationError {
        case .serverError:
            return AFError.responseValidationFailed(reason: .customValidationFailed(error: authenticationError))
        case let .emptyResponse(statusCode):
            return AFError.responseValidationFailed(reason: .unacceptableStatusCode(code: statusCode))
        case .invalidTokenResponse:
            return AFError.responseSerializationFailed(reason: .decodingFailed(error: authenticationError))
        }
    }

    private static func api(session: Session) -> HAAuthAPI {
        api(transport: AlamofireAuthTransport(session: session))
    }

    /// The client is looked up for each request, like every other value the environment provides.
    private static func api(transport: HAAuthTransport) -> HAAuthAPI {
        HAAuthAPI(
            client: .homeAssistant(isDebug: HANetworkingEnvironment.current.isDebug),
            transport: transport
        )
    }

    /// Where the server's token endpoint is, and what to reach it with.
    private func endpoint() throws -> (url: URL, api: HAAuthAPI) {
        #if os(watchOS)
        // Like the watch's other requests, through the iPhone when it is near. That is also how a server is
        // reached that only has an address the watch may not use by itself: the iPhone puts its own in place.
        guard let activeURL = try? activeURL() else {
            guard WatchRequestRelay.isAvailable,
                  let url = WatchRelayURLRebase.configuredBases(of: server.info.connection).first else {
                throw ServerConnectionError.noActiveURL(server.info.name)
            }
            return (url, Self.api(transport: WatchAuthTransport(server: server, isDirectAllowed: false)))
        }
        return (activeURL, Self.api(transport: WatchAuthTransport(server: server, isDirectAllowed: true)))
        #else
        return try (activeURL(), Self.api(session: session))
        #endif
    }
}

public extension Error {
    var authenticationAPIError: AuthenticationAPI.AuthenticationError? {
        if let authenticationError = self as? AuthenticationAPI.AuthenticationError {
            return authenticationError
        }

        return (self as? AFError)?.underlyingError as? AuthenticationAPI.AuthenticationError
    }
}
