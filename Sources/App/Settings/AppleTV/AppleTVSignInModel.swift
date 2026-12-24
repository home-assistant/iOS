import Foundation
import HADevicePairing
import PromiseKit
import Shared

/// Signs an Apple TV in to one of the app's servers.
///
/// The person logs in on the phone, on the server's own page, and the authorization code that ends
/// the login goes to the Apple TV, encrypted with the key in its QR code. The TV exchanges it for
/// tokens of its own: neither the phone's session nor its tokens are shared with it.
@MainActor
final class AppleTVSignInModel: ObservableObject {
    enum State: Equatable {
        /// Waiting for a server to be chosen.
        case ready
        /// The login page is up.
        case loggingIn
        /// The Apple TV is signing in.
        case sending
        case signedIn
    }

    typealias Login = @MainActor (OnboardingAuthLoginViewModel) async throws -> String
    typealias Send = (PairingOffer, PairingGrant) async throws -> PairingReply

    @Published private(set) var state: State = .ready
    /// The login page to show.
    @Published var login: OnboardingAuthLoginViewModel?
    @Published var error: AppleTVSignInError?

    let offer: PairingOffer
    private let waitForLogin: Login
    private let send: Send

    init(
        offer: PairingOffer,
        waitForLogin: @escaping Login = { try await $0.resultPromise.asyncValue().code },
        send: @escaping Send = { try await PairingSender(offer: $0).send($1) }
    ) {
        self.offer = offer
        self.waitForLogin = waitForLogin
        self.send = send
    }

    func signIn(to server: Server) async {
        guard state == .ready else {
            return
        }
        error = nil
        do {
            try await signInTV(to: server)
            state = .signedIn
        } catch let error as AppleTVSignInError {
            state = .ready
            self.error = error
        } catch let error as PairingError {
            Current.Log.error("Signing in an Apple TV failed: \(error)")
            state = .ready
            self.error = AppleTVSignInError(error)
        } catch {
            state = .ready
            if !error.isCancelled {
                Current.Log.error("Signing in an Apple TV failed: \(error)")
                self.error = .refused
            }
        }
    }

    private func signInTV(to server: Server) async throws {
        let name = server.info.name
        let connection = server.info.connection
        guard connection.clientCertificate == nil else {
            throw AppleTVSignInError.clientCertificateRequired(serverName: name)
        }
        guard let urlType = ServerReauthentication.loginURLType(for: server),
              let baseURL = connection.address(for: urlType) else {
            throw AppleTVSignInError.serverUnreachable(serverName: name)
        }
        let details = try OnboardingAuthDetails(baseURL: baseURL)
        details.exceptions = connection.securityExceptions

        state = .loggingIn
        let page = OnboardingAuthLoginViewModel(authDetails: details)
        login = page
        defer { login = nil }
        let code = try await waitForLogin(page)
        login = nil

        state = .sending
        let reply = try await send(offer, PairingGrant(
            serverName: name,
            serverURLs: Self.addresses(of: connection),
            authorizationCode: code,
            clientID: details.request.client.clientID
        ))
        if let error = AppleTVSignInError(reply, serverName: name) {
            throw error
        }
    }

    /// Where the Apple TV can find the server, the home network's address first: that is where a
    /// television is.
    static func addresses(of connection: ConnectionInfo) -> [URL] {
        [ConnectionInfo.URLType.internal, .external, .remoteUI]
            .compactMap { connection.address(for: $0) }
            .reduce(into: []) { urls, url in
                if !urls.contains(url) {
                    urls.append(url)
                }
            }
    }
}
