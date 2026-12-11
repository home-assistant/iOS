import Alamofire
import Foundation
import HAAuthKit
import HAKit
import PromiseKit

/// A server's tokens for the rest of the app: a valid access token on request, and the Alamofire
/// authenticator that signs requests with it.
///
/// The rules live in HAAuthKit's `HATokenManager` (one refresh at a time, a refused refresh
/// token is never sent again, an answer that arrives after a new login is dropped). This class points
/// it at the app's pieces: the server's stored token, the server's active URL and TLS setup, the
/// re-authentication prompt, and the PromiseKit and Alamofire callers that predate it.
public final class TokenManager: @unchecked Sendable {
    public enum TokenError: LocalizedError {
        case tokenUnavailable
        case expired
        case connectionFailed
        /// The stored credentials are dead and only a new login replaces them, so nothing was sent.
        case reauthenticationRequired

        public var errorDescription: String? {
            switch self {
            case .tokenUnavailable:
                return L10n.TokenError.tokenUnavailable
            case .expired:
                return L10n.TokenError.expired
            case .connectionFailed:
                return L10n.TokenError.connectionFailed
            case .reauthenticationRequired:
                return L10n.TokenError.reauthenticationRequired
            }
        }
    }

    public let server: Server
    private let authenticationAPI: AuthenticationAPI
    private let manager: HATokenManager

    public init(server: Server) {
        let authenticationAPI = AuthenticationAPI(server: server)
        self.authenticationAPI = authenticationAPI
        self.server = server
        self.manager = HATokenManager(
            store: ServerTokenStore(server: server),
            refresh: { tokenInfo in
                do {
                    return try await HATokenInfo(
                        authenticationAPI.refreshTokenWith(tokenInfo: TokenInfo(tokenInfo)).asyncValue()
                    )
                } catch {
                    // The refusal as HAAuthKit knows it, which is how it tells a dead session from a
                    // request that merely failed.
                    throw error.authenticationAPIError ?? error
                }
            },
            history: RefreshTokenHistory(),
            historyIdentifier: server.identifier.rawValue,
            now: { HANetworkingEnvironment.current.date() },
            logger: .networkingEnvironment
        )
        // Refusals are permanent: Home Assistant drops the session, and each further attempt is
        // logged there as a failed login. HACore performs the actual client-event log + unsubscribe
        // + disconnect + onboarding-needed via this seam, on the main thread.
        manager.onReauthenticationRequired = { [server] reason in
            switch reason {
            case let .refreshTokenRejected(error):
                HANetworkingEnvironment.current.handleReauthenticationRequired(
                    server,
                    error.statusCode,
                    String(describing: error)
                )
            case .missingRefreshToken:
                // A server recovered from the GRDB mirror carries no credentials, and since no
                // request ever goes out, nothing else would raise the prompt for it.
                HANetworkingEnvironment.current.handleReauthenticationRequired(server, 0, "no refresh token stored")
            }
        }
    }

    /// After authenticating with the server and getting a code, call this method to exchange the code for
    /// an auth token.
    /// - Parameter code: Code acquired by authenticating with an authenticaiton provider.
    public static func initialToken(
        code: String,
        connectionInfo: inout ConnectionInfo
    ) async throws -> TokenInfo {
        guard let url = await connectionInfo.activeURL() else {
            throw ServerConnectionError.noActiveURL("Unknown - Initial token config")
        }

        let exceptions = connectionInfo.securityExceptions
        let clientCertificate = connectionInfo.clientCertificate

        return try await AuthenticationAPI.fetchToken(
            authorizationCode: code,
            baseURL: url,
            exceptions: exceptions,
            clientCertificate: clientCertificate
        ).asyncValue()
    }

    // Request the server revokes the current token.
    public func revokeToken() -> Promise<Bool> {
        authenticationAPI.revokeToken(tokenInfo: server.info.token)
    }

    /// Call after `revokeToken()` succeeded (the user logged out). Home Assistant drops the refresh
    /// token and with it every access token minted from it, so both are dead from that moment on;
    /// remembering the rejection keeps the app from re-sending them while the user logs back in, which
    /// the server would log as invalid auth and eventually answer with an IP ban.
    ///
    /// The stored refresh token is cleared so the revocation outlives this process, and the access token
    /// stays: clearing both is what `mirrorPlaceholderToken` is, which would make the server look like
    /// one restored from the keychain mirror.
    public func handleTokenRevoked() {
        manager.handleTokenRevoked()
    }

    /// Whether the stored refresh token has been both accepted and refused by whatever answers this
    /// server's address, meaning two Home Assistant systems answer it. See `RefreshTokenHistory`.
    public var isAnsweredByAnotherServer: Bool {
        manager.isAnsweredByAnotherServer
    }

    public var bearerToken: Promise<(String, Date)> {
        // Settled on the spot while the stored token is good, which is nearly every call.
        if let tokenInfo = manager.currentToken {
            return .value((tokenInfo.accessToken, tokenInfo.expiration))
        }

        return promise { [manager] in
            let tokenInfo = try await manager.refresh()
            HANetworkingEnvironment.current.log.info("providing token \(tokenInfo.accessToken.hash)")
            return (tokenInfo.accessToken, tokenInfo.expiration)
        }
    }

    /// Call when the server answered a request with HTTP 401 for an access token this manager handed
    /// out. The client-side expiration said the token was still valid, yet the server rejected it —
    /// typically because its refresh token was revoked (device deleted from the HA profile) or the
    /// server was restored from a backup. Without this, every poll re-sends the same rejected token,
    /// which the server logs as invalid auth and eventually answers with an IP ban.
    ///
    /// Remembering the rejection makes every future `bearerToken` refuse to hand the token out and go
    /// through a refresh instead: either the refresh mints a working token, or it fails with
    /// 400...403 and the reauthentication-required flow kicks in — in both cases the rejected token is
    /// never sent again. The expiration is also pushed into the past, but only as a best effort:
    /// `ServerInfo` equality considers two tokens with the same access/refresh pair equal, so the
    /// server store drops a write that changes nothing but the expiration, and it lands solely where
    /// there is no cache to coalesce against — an app extension invalidating a token the server just
    /// refused, which the other processes then read fresh.
    public func handleAccessTokenRejected(_ rejectedToken: String) {
        manager.handleAccessTokenRejected(rejectedToken)
    }

    public func authDictionaryForWebView(forceRefresh: Bool) -> Promise<[String: Any]> {
        promise { [manager] in
            try await manager.externalAuthPayload(forceRefresh: forceRefresh).dictionary
        }
    }

    // MARK: - Private helpers

    private func refreshToken() -> Promise<TokenInfo> {
        promise { [manager] in try await TokenInfo(manager.refresh()) }
    }

    /// Runs `body` as a promise, with the errors callers have always had from this class: the app's
    /// `TokenError` where HAAuthKit speaks its own, and the server's refusal as Alamofire wraps it.
    private func promise<Value>(_ body: @escaping () async throws -> Value) -> Promise<Value> {
        Promise { seal in
            Task {
                do {
                    try await seal.fulfill(body())
                } catch HATokenError.reauthenticationRequired {
                    seal.reject(TokenError.reauthenticationRequired)
                } catch {
                    seal.reject(AuthenticationAPI.alamofireError(for: error))
                }
            }
        }
    }
}

extension TokenManager: Authenticator {
    public var authenticationInterceptor: AuthenticationInterceptor<TokenManager> {
        AuthenticationInterceptor(authenticator: self, credential: server.info.token, refreshWindow: nil)
    }

    /// Signs the request with the token in the store rather than with the credential Alamofire hands
    /// back.
    ///
    /// `AuthenticationInterceptor` keeps the credential it was built with and only replaces it after a
    /// refresh it drove itself. Re-authentication mints a token through an entirely different path (the
    /// login web view exchanging a fresh authorization code), so that snapshot outlives it: every
    /// request the session sends afterwards carries the access token the server already rejected, which
    /// Home Assistant logs as invalid auth, and since the session lives as long as the cached
    /// `HomeAssistantAPI`, only relaunching the app stopped it. The store is the single source of truth
    /// here, the same way `ServerRequestAdapter` resolves the active URL fresh per request.
    public func apply(_ credential: TokenInfo, to urlRequest: inout URLRequest) {
        urlRequest.headers.add(.authorization(bearerToken: server.info.token.accessToken))
    }

    public func refresh(
        _ credential: TokenInfo,
        for session: Session,
        completion: @escaping (Swift.Result<TokenInfo, Error>) -> Void
    ) {
        firstly {
            refreshToken()
        }.done { token in
            completion(.success(token))
        }.catch { error in
            completion(.failure(error))
        }
    }

    public func didRequest(
        _ urlRequest: URLRequest,
        with response: HTTPURLResponse,
        failDueToAuthenticationError error: Error
    ) -> Bool {
        switch response.statusCode {
        case 401:
            return true
        default:
            return false
        }
    }

    /// Compared against the stored token for the same reason `apply` signs with it: a 401 for a request
    /// that carried a superseded token has to be retried with the current one instead of being taken as
    /// a rejection of the token the interceptor still has cached.
    public func isRequest(_ urlRequest: URLRequest, authenticatedWith credential: TokenInfo) -> Bool {
        let bearerToken = HTTPHeader.authorization(bearerToken: server.info.token.accessToken).value
        return urlRequest.headers["Authorization"] == bearerToken
    }
}
