import Foundation
import HADevicePairing
import PromiseKit
import Shared

/// Signs the paired Apple Watch in to the app's servers, one after the other, with one scanned code.
///
/// The person logs in on the phone, on the server's own page, and the authorization code that ends the
/// login goes to the watch, encrypted with the key in its QR code. The watch exchanges it for tokens of
/// its own: the phone never sees them.
@MainActor
final class AppleWatchSignInModel: ObservableObject {
    typealias Login = @MainActor (OnboardingAuthLoginViewModel) async throws -> String
    typealias Send = (WatchPairingOffer, WatchPairingGrant) async throws -> PairingReply
    typealias Ask = () async -> [String: Any]?
    typealias Pause = () async throws -> Void

    struct Failure: Equatable {
        let error: AppleWatchSignInError
        let server: Server
        /// What the person logged in for, unless the server did not take it.
        var authorization: AppleWatchAuthorization?
    }

    /// How long a watch that does not answer is tried for. The wrist it is on is often down by now.
    private static let patience: TimeInterval = 60

    /// The server the watch is being signed in to, from the login on.
    @Published private(set) var current: Server?
    /// The login page to show.
    @Published var login: OnboardingAuthLoginViewModel?
    @Published var failure: Failure?
    /// Whether the login is on its way to the watch, which has to be awake for it.
    @Published private(set) var isSending = false
    /// Whether the watch is being asked how it is signed in.
    @Published private(set) var isChecking = true

    /// Whether the store has the word of the watch whose code was scanned, and not of one there was before.
    private var isVerified = false
    private var signedIn: Set<Identifier<Server>> = []
    private var signIn: Task<Void, Never>?

    /// The server to sign in to whether or not the watch is already.
    let renewing: Server?
    private let offer: WatchPairingOffer
    private let store: AppleWatchSignInStore
    private let waitForLogin: Login
    private let send: Send
    private let askWatch: Ask
    private let pause: Pause

    init(
        offer: WatchPairingOffer,
        renewing: Server? = nil,
        store: AppleWatchSignInStore? = nil,
        waitForLogin: @escaping Login = { try await $0.resultPromise.asyncValue().code },
        send: @escaping Send = { try await AppleWatchSignInLink.send($1, to: $0) },
        askWatch: @escaping Ask = { await AppleWatchSignInLink.states() },
        pause: @escaping Pause = { try await Task.sleep(for: .seconds(2)) }
    ) {
        self.offer = offer
        self.renewing = renewing
        self.store = store ?? .shared
        self.waitForLogin = waitForLogin
        self.send = send
        self.askWatch = askWatch
        self.pause = pause
    }

    /// Asks the watch how it is signed in. What the phone last heard may be of another watch.
    func checkWatch() async {
        if let answer = await askWatch() {
            isVerified = true
            store.update(from: answer)
        }
        isChecking = false
    }

    /// - Parameter lastKnown: what the store has. That the watch is signed in is not taken from it before the
    ///   watch has said so itself, as there would be no way to sign in to that server.
    func state(of server: Server, lastKnown: WatchSignInState) -> WatchSignInState {
        if signedIn.contains(server.identifier) {
            return .own
        }
        if server == renewing, lastKnown == .own {
            return .signedOut
        }
        return lastKnown == .own && !isVerified ? .unknown : lastKnown
    }

    /// Signs in until it is done or ``stop()`` is called.
    func start(_ server: Server, with authorization: AppleWatchAuthorization? = nil) {
        guard signIn == nil else { return }
        signIn = Task {
            await signIn(to: server, with: authorization)
            signIn = nil
        }
    }

    func stop() {
        signIn?.cancel()
    }

    /// - Parameter authorization: of a login the watch did not get to use, to not ask for another.
    func signIn(to server: Server, with authorization: AppleWatchAuthorization? = nil) async {
        guard current == nil else {
            return
        }
        current = server
        failure = nil
        defer { current = nil }
        var authorization = authorization.flatMap { $0.isExpired ? nil : $0 }
        do {
            let code: String
            if let authorization {
                code = authorization.code
            } else {
                code = try await logIn(to: server)
                authorization = AppleWatchAuthorization(code: code)
            }
            let reply = try await sendUntilAnswered(WatchPairingGrant(
                serverID: server.identifier.rawValue,
                serverName: server.info.name,
                authorizationCode: code
            ))
            if let error = AppleWatchSignInError(reply, serverName: server.info.name) {
                throw error
            }
            signedIn.insert(server.identifier)
            store.markSignedIn(to: server)
            // The watch shows what the phone knows of the server, and a phone set up a moment ago may not have
            // read it yet. What is read is sent to the watch.
            Current.appDatabaseUpdater.update(server: server, forceUpdate: false, showProgress: false)
        } catch let error as AppleWatchSignInError {
            fail(error, server: server, authorization: authorization)
        } catch let error as PairingError {
            fail(AppleWatchSignInError(error), server: server, authorization: authorization)
        } catch {
            if !error.isCancelled, !(error is CancellationError) {
                Current.Log.error("The login for the watch failed: \(error)")
                fail(.refused, server: server)
            }
        }
    }

    /// Tries for a while, as the watch does not answer while its app is not on the screen.
    private func sendUntilAnswered(_ grant: WatchPairingGrant) async throws -> PairingReply {
        isSending = true
        defer { isSending = false }
        let deadline = Current.date().addingTimeInterval(Self.patience)
        while Current.date() < deadline {
            do {
                return try await send(offer, grant)
            } catch AppleWatchSignInError.unreachable {
                try await pause()
            }
        }
        return try await send(offer, grant)
    }

    private func fail(
        _ error: AppleWatchSignInError,
        server: Server,
        authorization: AppleWatchAuthorization? = nil
    ) {
        Current.Log.error("Signing in the watch failed: \(error)")
        failure = Failure(error: error, server: server, authorization: error == .refused ? nil : authorization)
    }

    private func logIn(to server: Server) async throws -> String {
        let connection = server.info.connection
        guard let type = ServerReauthentication.loginURLType(for: server),
              let url = connection.address(for: type) else {
            throw AppleWatchSignInError.serverUnreachable(serverName: server.info.name)
        }
        let details = try OnboardingAuthDetails(baseURL: url)
        details.exceptions = connection.securityExceptions
        details.clientCertificate = connection.clientCertificate

        let page = OnboardingAuthLoginViewModel(authDetails: details)
        login = page
        defer { login = nil }
        return try await waitForLogin(page)
    }
}
