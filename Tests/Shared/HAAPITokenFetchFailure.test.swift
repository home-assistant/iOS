import Alamofire
import HAKit
import HAKit_Mocks
import OHHTTPStubs
import OHHTTPStubsSwift
import PromiseKit
@testable import Shared
import XCTest

class AuthenticationAPIActiveURLTests: XCTestCase {
    func testSessionPresentsClientCertificatesEvenWhenNoneWasStoredAtInit() {
        let api = AuthenticationAPI(server: Server.fake())

        XCTAssertTrue(api.session.delegate is ClientCertificateSessionDelegate)
    }

    /// Websocket auth waits on token refresh, so token refresh must never depend on the async
    /// network-info path: here that path hangs outright, and the refresh must still settle.
    func testRefreshTokenSettlesEvenWhenNetworkInfoRefreshHangs() async {
        let previousRefreshNetworkInformation = Current.connectivity.refreshNetworkInformation
        defer { Current.connectivity.refreshNetworkInformation = previousRefreshNetworkInformation }
        Current.connectivity.refreshNetworkInformation = {
            try? await Task.sleep(nanoseconds: 60 * 1_000_000_000)
        }

        let server = Server.fake(update: { info in
            info.connection.set(address: nil, for: .external)
        })
        let api = AuthenticationAPI(server: server)

        do {
            _ = try await api.refreshedToken(for: server.info.token)
            XCTFail("a refresh has nowhere to go without an active URL")
        } catch {
            XCTAssertTrue(error is ServerConnectionError)
        }
    }

    /// Revoking resolves the address the same way, so it settles too when there is none.
    func testRevokeTokenIsRejectedWithoutAnActiveURL() {
        let server = Server.fake(update: { info in
            info.connection.set(address: nil, for: .external)
        })
        let api = AuthenticationAPI(server: server)

        let rejected = expectation(description: "revoke rejected without an active URL")
        api.revokeToken(tokenInfo: server.info.token).catch { error in
            XCTAssertTrue(error is ServerConnectionError)
            rejected.fulfill()
        }

        wait(for: [rejected], timeout: 1)
    }

    func testInitialTokenNeedsAnAddressToExchangeTheCodeAt() async {
        var connectionInfo = ServerInfo.fake().connection
        connectionInfo.set(address: nil, for: .external)

        do {
            _ = try await TokenManager.initialToken(code: "code", connectionInfo: &connectionInfo)
            XCTFail("a code cannot be exchanged without an address")
        } catch {
            XCTAssertTrue(error is ServerConnectionError)
        }
    }

    /// The token manager reads a refused refresh as the server gave it, which is how it tells a
    /// session that ended from a request that merely failed.
    func testRefusedRefreshIsThrownAsTheServersReason() async {
        let descriptor = stub(condition: { $0.url?.path == "/auth/token" }, response: { _ in
            HTTPStubsResponse(jsonObject: ["error": "invalid_grant"], statusCode: 400, headers: nil)
        })
        defer { HTTPStubs.removeStub(descriptor) }
        let server = Server.fake()
        let api = AuthenticationAPI(server: server)

        do {
            _ = try await api.refreshedToken(for: server.info.token)
            XCTFail("a refused refresh must not hand out a token")
        } catch {
            XCTAssertEqual(
                error as? AuthenticationAPI.AuthenticationError,
                .serverError(statusCode: 400, errorCode: "invalid_grant", error: nil)
            )
        }
    }

    /// Callers that predate async, logs and the onboarding error screen know a refused token request
    /// as Alamofire's failed validation wrapping the server's reason.
    func testRefusedExchangeIsReportedAsAFailedValidationWrappingTheReason() async throws {
        let descriptor = stub(condition: { $0.url?.path == "/auth/token" }, response: { _ in
            HTTPStubsResponse(jsonObject: ["error": "invalid_request"], statusCode: 400, headers: nil)
        })
        defer { HTTPStubs.removeStub(descriptor) }
        let baseURL = try XCTUnwrap(URL(string: "http://127.0.0.1:8123"))

        do {
            _ = try await AuthenticationAPI.fetchToken(
                authorizationCode: "code",
                baseURL: baseURL,
                exceptions: SecurityExceptions()
            ).asyncValue()
            XCTFail("a refused exchange must not hand out a token")
        } catch {
            guard case AFError.responseValidationFailed(reason: .customValidationFailed) = error else {
                return XCTFail("expected Alamofire's failed validation, got \(error)")
            }
            XCTAssertEqual(
                error.authenticationAPIError,
                .serverError(statusCode: 400, errorCode: "invalid_request", error: nil)
            )
        }
    }

    func testTokenEndpointAnswersKeepTheirAlamofireErrors() {
        let refusal = AuthenticationAPI.AuthenticationError.serverError(statusCode: 403, errorCode: nil, error: "No")
        guard case AFError.responseValidationFailed(reason: .customValidationFailed) =
            AuthenticationAPI.alamofireError(for: refusal) else {
            return XCTFail("a refusal is a failed validation wrapping the reason")
        }
        XCTAssertEqual(AuthenticationAPI.alamofireError(for: refusal).authenticationAPIError, refusal)

        // A refusal with nothing in it never carried a reason, so it is not read as one.
        let empty = AuthenticationAPI.alamofireError(
            for: AuthenticationAPI.AuthenticationError
                .emptyResponse(statusCode: 401)
        )
        guard case AFError.responseValidationFailed(reason: .unacceptableStatusCode(code: 401)) = empty else {
            return XCTFail("an empty refusal is an unacceptable status code")
        }
        XCTAssertNil(empty.authenticationAPIError)

        let notAToken = AuthenticationAPI.alamofireError(
            for: AuthenticationAPI.AuthenticationError
                .invalidTokenResponse
        )
        guard case AFError.responseSerializationFailed(reason: .decodingFailed) = notAToken else {
            return XCTFail("an answer that is not a token is a failed decoding")
        }
        XCTAssertEqual(notAToken.authenticationAPIError?.shouldRequireReauthentication, false)

        let other = URLError(.timedOut)
        XCTAssertEqual(AuthenticationAPI.alamofireError(for: other) as? URLError, other)

        // The reason is read from the refusal itself as well as from Alamofire's wrapping of it.
        XCTAssertEqual(refusal.authenticationAPIError, refusal)
        XCTAssertNil(other.authenticationAPIError)
    }

    /// The token requests go out through the app's Alamofire session, and come back as the body with
    /// the HTTP response whatever its status, or as the failure.
    func testAFinishedRequestIsHandedOverAsItsAnswerOrItsFailure() throws {
        let url = try XCTUnwrap(URL(string: "http://127.0.0.1:9/auth/token"))
        let response = try XCTUnwrap(HTTPURLResponse(url: url, statusCode: 403, httpVersion: nil, headerFields: nil))

        let answered = try AlamofireAuthTransport.answer(from: .success(Data("No".utf8)), response: response).get()
        XCTAssertEqual(answered.0, Data("No".utf8))
        XCTAssertEqual(answered.1.statusCode, 403)

        let empty = try AlamofireAuthTransport.answer(from: .success(nil), response: response).get()
        XCTAssertEqual(empty.0, Data())

        XCTAssertThrowsError(
            try AlamofireAuthTransport.answer(from: .failure(.explicitlyCancelled), response: response).get()
        ) { error in
            XCTAssertTrue((error as? AFError)?.isExplicitlyCancelledError == true)
        }
        XCTAssertThrowsError(try AlamofireAuthTransport.answer(from: .success(Data()), response: nil).get()) { error in
            XCTAssertEqual((error as? URLError)?.code, .badServerResponse)
        }
    }

    /// Debug builds are a client of their own, with their own callback scheme, so a development build
    /// and the App Store one can be installed side by side.
    func testTheAppLogsInAsItsReleaseOrDebugClient() {
        XCTAssertEqual(
            HAAuthClient.homeAssistant(isDebug: false),
            HAAuthClient(clientID: "https://home-assistant.io/iOS", redirectURI: "homeassistant://auth-callback")
        )
        XCTAssertEqual(
            HAAuthClient.homeAssistant(isDebug: true),
            HAAuthClient(
                clientID: "https://home-assistant.io/iOS/dev-auth",
                redirectURI: "homeassistant-dev://auth-callback"
            )
        )
    }
}

class HAAPITokenFetchFailureTests: XCTestCase {
    private func drainMainQueue(cycles: Int = 2) {
        let expectation = expectation(description: "drain main queue")

        func schedule(_ remaining: Int) {
            DispatchQueue.main.async {
                if remaining == 0 {
                    expectation.fulfill()
                } else {
                    schedule(remaining - 1)
                }
            }
        }

        schedule(cycles)
        wait(for: [expectation], timeout: 10.0)
    }

    func testTokenFetchFailureMarksRevokedCredentialsAsPermanent() {
        let error = AFError.responseValidationFailed(reason: .customValidationFailed(
            error: AuthenticationAPI.AuthenticationError.serverError(
                statusCode: 400,
                errorCode: "invalid_grant",
                error: nil
            )
        ))

        let failure = HomeAssistantAPI.tokenFetchFailure(from: error)

        XCTAssertTrue(failure.shouldDisconnectPermanently)
        XCTAssertTrue(failure.errorDescription?.contains("invalid_grant") == true)
    }

    /// Once the token manager refuses to send credentials the server already rejected, the websocket
    /// never gets a token again, so the reconnect loop has to stop on that refusal exactly as it does
    /// on the server's own rejection — otherwise it spins until the user logs back in.
    func testTokenFetchFailureMarksALocalRefusalAsPermanent() {
        let failure = HomeAssistantAPI.tokenFetchFailure(from: TokenManager.TokenError.reauthenticationRequired)

        XCTAssertTrue(failure.shouldDisconnectPermanently)
    }

    /// A token that merely lapsed is refreshed on the next attempt, so it must stay retriable.
    func testTokenFetchFailureLeavesAnExpiredTokenRetryable() {
        let failure = HomeAssistantAPI.tokenFetchFailure(from: TokenManager.TokenError.expired)

        XCTAssertFalse(failure.shouldDisconnectPermanently)
    }

    func testTokenFetchFailureLeavesTransientErrorsRetryable() {
        let failure = HomeAssistantAPI.tokenFetchFailure(from: URLError(.notConnectedToInternet))

        XCTAssertFalse(failure.shouldDisconnectPermanently)
    }

    func testConnectionDelegateStopsReconnectLoopForPermanentTokenFetchFailure() {
        let api = HomeAssistantAPI(server: .fake())
        let connection = HAMockConnection()
        connection.delegate = api
        api.connection = connection

        connection.setState(.disconnected(reason: .waitingToReconnect(
            lastError: HomeAssistantAPI.TokenFetchFailure(
                underlyingType: "fatal",
                shouldDisconnectPermanently: true
            ),
            atLatest: Date(),
            retryCount: 1
        )), waitForQueue: false)

        drainMainQueue()

        XCTAssertEqual(connection.state, .disconnected(reason: .disconnected))
    }

    func testConnectionDelegateKeepsRetryingForNonPermanentTokenFetchFailure() {
        let api = HomeAssistantAPI(server: .fake())
        let connection = HAMockConnection()
        connection.delegate = api
        api.connection = connection

        let expectedState = HAConnectionState.disconnected(reason: .waitingToReconnect(
            lastError: HomeAssistantAPI.TokenFetchFailure(
                underlyingType: "transient",
                shouldDisconnectPermanently: false
            ),
            atLatest: Date(),
            retryCount: 1
        ))

        connection.setState(expectedState, waitForQueue: false)

        drainMainQueue()

        XCTAssertEqual(connection.state, expectedState)
    }

    func testConnectionDelegateRecoversFromRejectedStateWhenReconnectSucceeds() {
        let priorDelays = HomeAssistantAPI.rejectedReconnectDelays
        HomeAssistantAPI.rejectedReconnectDelays = [0, 0, 0]
        defer { HomeAssistantAPI.rejectedReconnectDelays = priorDelays }

        let api = HomeAssistantAPI(server: .fake())
        let connection = HAMockConnection()
        connection.delegate = api
        api.connection = connection

        connection.setState(.disconnected(reason: .rejected), waitForQueue: false)
        drainMainQueue(cycles: 10)

        // HAKit won't auto-reconnect a rejected connection, but our delegate explicitly retries; the
        // mock's connect() succeeds, so the rejection is recovered instead of dead-ending the socket.
        XCTAssertEqual(connection.state, .ready(version: "1.0-mock"))
    }

    func testConnectionDelegateMarksAccessTokenRejectedWhenWebSocketIsRejected() {
        let priorDelays = HomeAssistantAPI.rejectedReconnectDelays
        HomeAssistantAPI.rejectedReconnectDelays = [0, 0, 0]
        defer { HomeAssistantAPI.rejectedReconnectDelays = priorDelays }

        // The token still looks valid to us (expires in an hour), so nothing would ever refresh it and
        // every reconnect would re-send the token the server just rejected.
        let server = Server.fake()
        let api = HomeAssistantAPI(server: server)
        let connection = RejectingMockConnection()
        connection.delegate = api
        api.connection = connection

        connection.setState(.disconnected(reason: .rejected))
        drainMainQueue(cycles: 20)

        XCTAssertEqual(server.info.token.expiration, .distantPast)
    }

    func testConnectionDelegateGivesUpAfterExhaustingRejectedReconnectBudget() {
        let priorDelays = HomeAssistantAPI.rejectedReconnectDelays
        HomeAssistantAPI.rejectedReconnectDelays = [0, 0, 0]
        defer { HomeAssistantAPI.rejectedReconnectDelays = priorDelays }

        let api = HomeAssistantAPI(server: .fake())
        let connection = RejectingMockConnection()
        connection.delegate = api
        api.connection = connection

        connection.setState(.disconnected(reason: .rejected))
        drainMainQueue(cycles: 20)

        // One reconnect per backoff entry, then we stop — a genuinely-invalid token must not loop forever
        // (which would keep tripping HA's auth-ban endpoint).
        XCTAssertEqual(connection.connectCount, 3)
        XCTAssertEqual(connection.state, .disconnected(reason: .rejected))
    }
}

/// A minimal `HAConnection` whose `connect()` always lands back in the rejected state, used to exercise
/// the reconnect-budget cap. `HAMockConnection` is `public` (not `open`), so it can't be subclassed here.
private final class RejectingMockConnection: HAConnection {
    weak var delegate: HAConnectionDelegate?
    var configuration: HAConnectionConfiguration = .fake
    var callbackQueue: DispatchQueue = .main
    private(set) var connectCount = 0
    lazy var caches: HACachesContainer = .init(connection: self)

    private(set) var state: HAConnectionState = .disconnected(reason: .disconnected) {
        didSet {
            callbackQueue.async { [self, state] in
                delegate?.connection(self, didTransitionTo: state)
            }
        }
    }

    func setState(_ state: HAConnectionState) {
        self.state = state
    }

    func connect() {
        connectCount += 1
        state = .disconnected(reason: .rejected)
    }

    func disconnect() {
        state = .disconnected(reason: .disconnected)
    }

    private func noopCancellable() -> HACancellable { HAMockCancellable {} }

    func send(_ request: HARequest, completion: @escaping (Swift.Result<HAData, HAError>) -> Void) -> HACancellable {
        noopCancellable()
    }

    func send<T>(
        _ request: HATypedRequest<T>,
        completion: @escaping (Swift.Result<T, HAError>) -> Void
    ) -> HACancellable {
        noopCancellable()
    }

    func subscribe(
        to request: HARequest,
        handler: @escaping (HACancellable, HAData) -> Void
    ) -> HACancellable {
        noopCancellable()
    }

    func subscribe(
        to request: HARequest,
        initiated: @escaping (Swift.Result<HAData, HAError>) -> Void,
        handler: @escaping (HACancellable, HAData) -> Void
    ) -> HACancellable {
        noopCancellable()
    }

    func subscribe<T>(
        to request: HATypedSubscription<T>,
        handler: @escaping (HACancellable, T) -> Void
    ) -> HACancellable {
        noopCancellable()
    }

    func subscribe<T>(
        to request: HATypedSubscription<T>,
        initiated: @escaping (Swift.Result<HAData, HAError>) -> Void,
        handler: @escaping (HACancellable, T) -> Void
    ) -> HACancellable {
        noopCancellable()
    }
}

class HAAPIAutomaticWebSocketConnectTests: XCTestCase {
    private func drainMainQueue(cycles: Int = 2) {
        let expectation = expectation(description: "drain main queue")

        func schedule(_ remaining: Int) {
            DispatchQueue.main.async {
                if remaining == 0 {
                    expectation.fulfill()
                } else {
                    schedule(remaining - 1)
                }
            }
        }

        schedule(cycles)
        wait(for: [expectation], timeout: 10.0)
    }

    func testAutomaticConnectStartsDisconnectedConnection() {
        let api = HomeAssistantAPI(server: .fake())
        let connection = HAMockConnection()
        api.connection = connection

        api.connectWebSocketIfNeeded()
        drainMainQueue()

        XCTAssertEqual(connection.state, .ready(version: "1.0-mock"))
    }

    func testAutomaticConnectPreservesWaitingToReconnectState() {
        let api = HomeAssistantAPI(server: .fake())
        let connection = HAMockConnection()
        api.connection = connection

        let expectedState = HAConnectionState.disconnected(reason: .waitingToReconnect(
            lastError: URLError(.cannotConnectToHost),
            atLatest: Date(timeIntervalSinceNow: 30),
            retryCount: 3
        ))
        connection.setState(expectedState)

        api.connectWebSocketIfNeeded()
        drainMainQueue()

        XCTAssertEqual(connection.state, expectedState)
    }

    func testAutomaticConnectReevaluatesSocketStuckConnecting() {
        let api = HomeAssistantAPI(server: .fake())
        let connection = HAMockConnection()
        api.connection = connection

        connection.setState(.connecting)

        api.connectWebSocketIfNeeded()
        drainMainQueue()

        XCTAssertEqual(connection.state, .ready(version: "1.0-mock"))
    }

    func testConnectivityChangeReevaluatesSocketStuckConnecting() {
        let api = HomeAssistantAPI(server: .fake())
        let connection = HAMockConnection()
        api.connection = connection

        connection.setState(.connecting)

        NotificationCenter.default.post(name: Current.connectivity.connectivityDidChangeNotification(), object: nil)
        drainMainQueue()

        XCTAssertEqual(connection.state, .ready(version: "1.0-mock"))
    }

    func testConnectivityChangeLeavesIdleSocketDisconnected() {
        let api = HomeAssistantAPI(server: .fake())
        let connection = HAMockConnection()
        api.connection = connection

        NotificationCenter.default.post(name: Current.connectivity.connectivityDidChangeNotification(), object: nil)
        drainMainQueue()

        XCTAssertEqual(connection.state, .disconnected(reason: .disconnected))
    }

    func testConnectivityChangeLeavesWaitingToReconnectState() {
        let api = HomeAssistantAPI(server: .fake())
        let connection = HAMockConnection()
        api.connection = connection

        let expectedState = HAConnectionState.disconnected(reason: .waitingToReconnect(
            lastError: URLError(.cannotConnectToHost),
            atLatest: Date(timeIntervalSinceNow: 30),
            retryCount: 3
        ))
        connection.setState(expectedState)

        NotificationCenter.default.post(name: Current.connectivity.connectivityDidChangeNotification(), object: nil)
        drainMainQueue()

        XCTAssertEqual(connection.state, expectedState)
    }

    func testAutomaticConnectPreservesRejectedState() {
        let api = HomeAssistantAPI(server: .fake())
        let connection = HAMockConnection()
        api.connection = connection

        connection.setState(.disconnected(reason: .rejected))

        api.connectWebSocketIfNeeded()
        drainMainQueue()

        XCTAssertEqual(connection.state, .disconnected(reason: .rejected))
    }

    func testRetryAwareConnectionDoesNotReconnectWhileBackoffIsActive() {
        let underlying = HAMockConnection()
        // The mock otherwise flips to `.connecting` on any send; disable that so the test observes only
        // RetryAwareHAConnection's own connect gating, not the mock's behavior.
        underlying.automaticallyTransitionToConnecting = false
        let connection = RetryAwareHAConnection(underlying: underlying)
        let expectedState = HAConnectionState.disconnected(reason: .waitingToReconnect(
            lastError: URLError(.cannotConnectToHost),
            atLatest: Date(timeIntervalSinceNow: 30),
            retryCount: 3
        ))
        underlying.setState(expectedState)

        _ = connection.send(.init(type: .webSocket("ping")), completion: { _ in })
        drainMainQueue()

        XCTAssertEqual(underlying.state, expectedState)
    }

    func testRetryAwareConnectionReconnectsSocketRequestsFromIdleDisconnectedState() {
        let underlying = HAMockConnection()
        let connection = RetryAwareHAConnection(underlying: underlying)

        _ = connection.send(.init(type: .webSocket("ping")), completion: { _ in })
        drainMainQueue()

        XCTAssertEqual(underlying.state, .ready(version: "1.0-mock"))
    }

    func testRetryAwareConnectionReevaluatesSocketRequestsWhileConnecting() {
        let underlying = HAMockConnection()
        underlying.automaticallyTransitionToConnecting = false
        let connection = RetryAwareHAConnection(underlying: underlying)
        underlying.setState(.connecting)

        _ = connection.send(.init(type: .webSocket("ping")), completion: { _ in })
        drainMainQueue()

        XCTAssertEqual(underlying.state, .ready(version: "1.0-mock"))
    }

    func testRetryAwareConnectionDoesNotConnectRestRequests() {
        let underlying = HAMockConnection()
        // The mock otherwise flips to `.connecting` on any send; disable that so the test observes only
        // RetryAwareHAConnection's own connect gating, not the mock's behavior.
        underlying.automaticallyTransitionToConnecting = false
        let connection = RetryAwareHAConnection(underlying: underlying)

        _ = connection.send(.init(type: .rest(.get, "config")), completion: { _ in })
        drainMainQueue()

        XCTAssertEqual(underlying.state, .disconnected(reason: .disconnected))
        XCTAssertEqual(underlying.pendingRequests.count, 1)
    }
}
