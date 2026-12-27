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

    struct Failure: Equatable {
        let error: AppleWatchSignInError
        let server: Server
    }

    /// The server the watch is being signed in to, from the login on.
    @Published private(set) var current: Server?
    /// The login page to show.
    @Published var login: OnboardingAuthLoginViewModel?
    @Published var failure: Failure?

    private let offer: WatchPairingOffer
    private let store: AppleWatchSignInStore
    private let waitForLogin: Login
    private let send: Send

    init(
        offer: WatchPairingOffer,
        store: AppleWatchSignInStore = .shared,
        waitForLogin: @escaping Login = { try await $0.resultPromise.asyncValue().code },
        send: @escaping Send = { offer, grant in
            try await WatchPairingSender(offer: offer).send(grant) { try await AppleWatchSignInLink.exchange($0) }
        }
    ) {
        self.offer = offer
        self.store = store
        self.waitForLogin = waitForLogin
        self.send = send
    }

    func signIn(to server: Server) async {
        guard current == nil else {
            return
        }
        current = server
        failure = nil
        defer { current = nil }
        do {
            let code = try await logIn(to: server)
            let reply = try await send(offer, WatchPairingGrant(
                serverID: server.identifier.rawValue,
                serverName: server.info.name,
                authorizationCode: code
            ))
            if let error = AppleWatchSignInError(reply, serverName: server.info.name) {
                throw error
            }
            store.markSignedIn(to: server)
            // The watch shows what the phone knows of the server, and a phone set up a moment ago may not have
            // read it yet. What is read is sent to the watch.
            Current.appDatabaseUpdater.update(server: server, forceUpdate: false, showProgress: false)
        } catch let error as AppleWatchSignInError {
            fail(error, server: server)
        } catch let error as PairingError {
            fail(AppleWatchSignInError(error), server: server)
        } catch {
            if !error.isCancelled {
                Current.Log.error("The login for the watch failed: \(error)")
                fail(.refused, server: server)
            }
        }
    }

    private func fail(_ error: AppleWatchSignInError, server: Server) {
        Current.Log.error("Signing in the watch failed: \(error)")
        failure = Failure(error: error, server: server)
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
