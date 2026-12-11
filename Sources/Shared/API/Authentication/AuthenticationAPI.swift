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

    public func refreshTokenWith(tokenInfo: TokenInfo) -> Promise<TokenInfo> {
        // Like HAKit's connectionInfo closure, evaluate against cached network information:
        // websocket auth waits on token refresh, so this must stay off the async network-info
        // path, which can hang mid-flight (the cache is refreshed on connectivity changes).
        guard let activeUrl = server.activeURLUsingLastKnownNetworkState() else {
            return Promise(error: ServerConnectionError.noActiveURL(server.info.name))
        }

        let api = Self.api(session: session)
        return Promise { seal in
            Task {
                do {
                    try await seal.fulfill(TokenInfo(api.refresh(HATokenInfo(tokenInfo), serverURL: activeUrl)))
                } catch {
                    seal.reject(Self.alamofireError(for: error))
                }
            }
        }
    }

    public func revokeToken(tokenInfo: TokenInfo) -> Promise<Bool> {
        // Evaluated against cached network information for the same reason as refreshTokenWith.
        guard let activeUrl = server.activeURLUsingLastKnownNetworkState() else {
            return Promise(error: ServerConnectionError.noActiveURL(server.info.name))
        }

        let api = Self.api(session: session)
        return Promise { seal in
            Task {
                await api.revoke(refreshToken: tokenInfo.refreshToken, serverURL: activeUrl)
                seal.fulfill(true)
            }
        }
    }

    public static func fetchToken(
        authorizationCode: String,
        baseURL: URL,
        exceptions: SecurityExceptions,
        clientCertificate: ClientCertificate? = nil
    ) -> Promise<TokenInfo> {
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
        let api = api(session: session)
        return Promise { seal in
            Task {
                do {
                    try await seal.fulfill(TokenInfo(api.token(
                        authorizationCode: authorizationCode,
                        serverURL: baseURL
                    )))
                } catch {
                    seal.reject(Self.alamofireError(for: error))
                }
            }
        }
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

    /// The client is looked up for each request, like every other value the environment provides.
    private static func api(session: Session) -> HAAuthAPI {
        HAAuthAPI(
            client: .homeAssistant(isDebug: HANetworkingEnvironment.current.isDebug),
            transport: AlamofireAuthTransport(session: session)
        )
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
