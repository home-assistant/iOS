import Foundation
import HADevicePairing
import PromiseKit
import Shared

/// Signs an Apple TV in to one of the app's servers, or to one at an address the person enters.
///
/// The person logs in on the phone, on the server's own page, and the authorization code that ends
/// the login goes to the Apple TV, encrypted with the key in its QR code. The TV exchanges it for
/// tokens of its own: neither the phone's session nor its tokens are shared with it.
@MainActor
final class AppleTVSignInModel: ObservableObject {
    enum State: Equatable {
        /// Waiting for a server to be chosen.
        case ready
        /// Asking the server's addresses which of them the Apple TV could use.
        case checking
        /// The login page is up.
        case loggingIn
        /// The Apple TV is signing in.
        case sending
        case signedIn
    }

    typealias Login = @MainActor (OnboardingAuthLoginViewModel) async throws -> String
    /// Asks whether the client certificate of a server may be copied to the Apple TV.
    struct CertificateQuestion: Equatable {
        let serverName: String
    }

    typealias Material = (ClientCertificate) -> ClientCertificateTransferItem?
    typealias Check = (URL, SecurityExceptions) async -> AppleTVAddressCheck.Answer
    typealias Send = (PairingOffer, PairingGrant) async throws -> PairingReply

    @Published private(set) var state: State = .ready
    /// The login page to show.
    @Published var login: OnboardingAuthLoginViewModel?
    @Published var error: AppleTVSignInError?
    /// Answered with ``answerCertificateQuestion(copies:)``.
    @Published private(set) var certificateQuestion: CertificateQuestion?

    /// Whether the sheet is up. A login does not come up once it is gone.
    var isShown = true {
        didSet {
            if !isShown {
                answerCertificateQuestion(copies: false)
            }
        }
    }

    let offer: PairingOffer
    private let material: Material
    private let check: Check
    private let waitForLogin: Login
    private let send: Send
    private var certificateAnswer: CheckedContinuation<Bool, Never>?

    init(
        offer: PairingOffer,
        material: @escaping Material = {
            ClientCertificateManager.shared.transferMaterial(for: $0.keychainIdentifier)
        },
        check: @escaping Check = { await AppleTVAddressCheck(exceptions: $1).ask($0) },
        waitForLogin: @escaping Login = { try await $0.resultPromise.asyncValue().code },
        send: @escaping Send = { try await PairingSender(offer: $0).send($1) }
    ) {
        self.offer = offer
        self.material = material
        self.check = check
        self.waitForLogin = waitForLogin
        self.send = send
    }

    func signIn(to server: Server) async {
        await signIn { try await destination(of: server) }
    }

    /// - Parameter address: as it was entered, with or without `http://` or `https://`.
    func signIn(toAddress address: URL) async {
        await signIn { try await destination(at: address) }
    }

    /// A server as the Apple TV will know it.
    private struct Destination {
        let name: String
        /// Where the person logs in on the phone.
        let loginURL: URL
        /// Where the Apple TV can find the server.
        let addresses: [URL]
        var exceptions = SecurityExceptions()
        /// The client certificate to log in with, and to copy to the Apple TV.
        var certificate: (login: ClientCertificate, material: ClientCertificateTransferItem)?
    }

    private func signIn(to destination: () async throws -> Destination) async {
        guard state == .ready else {
            return
        }
        error = nil
        do {
            let destination = try await destination()
            guard isShown else {
                state = .ready
                return
            }
            try await signInTV(to: destination)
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

    private func destination(of server: Server) async throws -> Destination {
        let name = server.info.name
        let connection = server.info.connection
        guard let loginType = ServerReauthentication.loginURLType(for: server),
              let loginURL = connection.address(for: loginType) else {
            throw AppleTVSignInError.serverUnreachable(serverName: name)
        }
        guard let certificate = connection.clientCertificate else {
            return Destination(
                name: name,
                loginURL: loginURL,
                addresses: Self.addresses(of: connection),
                exceptions: connection.securityExceptions
            )
        }
        state = .checking
        let addresses = Self.addresses(of: connection)
        let answers = await answers(of: addresses, exceptions: connection.securityExceptions)
        let loginCandidates = [loginURL] + Self.loginAddresses(of: connection)
        guard answers.values.contains(where: { $0 != .notFound }) else {
            throw AppleTVSignInError.serverUnreachable(serverName: name)
        }
        // Asked whatever the addresses answered: one may hand out what anyone can read without a certificate,
        // and want it for the rest.
        let material = material(certificate)
        if let material, offer.takesCertificate, isShown, await copiesCertificate(serverName: name) {
            guard let loginURL = loginCandidates.first(where: { answers[$0] != .notFound }) else {
                throw AppleTVSignInError.serverUnreachable(serverName: name)
            }
            return Destination(
                name: name,
                loginURL: loginURL,
                addresses: addresses,
                exceptions: connection.securityExceptions,
                certificate: (certificate, material)
            )
        }
        // Without the certificate the Apple TV can only use the addresses that do without, and the login has
        // to run at one of them too.
        guard let loginURL = loginCandidates.first(where: { answers[$0] == .found }) else {
            if !offer.takesCertificate {
                throw AppleTVSignInError.updateRequired
            }
            throw material == nil
                ? AppleTVSignInError.clientCertificateMissing(serverName: name)
                : .clientCertificateRequired(serverName: name)
        }
        return Destination(
            name: name,
            loginURL: loginURL,
            addresses: addresses.filter { answers[$0] == .found },
            exceptions: connection.securityExceptions
        )
    }

    private func copiesCertificate(serverName: String) async -> Bool {
        await withCheckedContinuation { continuation in
            certificateAnswer = continuation
            certificateQuestion = CertificateQuestion(serverName: serverName)
        }
    }

    func answerCertificateQuestion(copies: Bool) {
        certificateQuestion = nil
        certificateAnswer?.resume(returning: copies)
        certificateAnswer = nil
    }

    /// What each address answers to a visitor without a client certificate.
    private func answers(
        of addresses: [URL],
        exceptions: SecurityExceptions
    ) async -> [URL: AppleTVAddressCheck.Answer] {
        await withTaskGroup(of: (URL, AppleTVAddressCheck.Answer).self) { group in
            for url in addresses {
                group.addTask { [check] in await (url, check(url, exceptions)) }
            }
            return await group.reduce(into: [:]) { $0[$1.0] = $1.1 }
        }
    }

    /// Where the person's password may go, the home network's address first. Not to Home Assistant Link when
    /// they opted out of it. One who chose the most secure connection does not want it sent in the clear on a
    /// network that is not known to be home either.
    private static func loginAddresses(of connection: ConnectionInfo) -> [URL] {
        let allowed = connection.availableAuthenticationURLTypes.compactMap { connection.address(for: $0) }
        return addresses(of: connection).filter { url in
            allowed.contains(url)
                && (connection.connectionAccessSecurityLevel != .mostSecure || url.scheme?.lowercased() == "https")
        }
    }

    private func destination(at address: URL) async throws -> Destination {
        state = .checking
        let candidates = Self.candidates(for: address)
        var isCertificateRequired = false
        for url in candidates {
            switch await check(url, SecurityExceptions()) {
            case .found: return Destination(name: url.host ?? url.absoluteString, loginURL: url, addresses: [url])
            case .clientCertificateRequired: isCertificateRequired = true
            case .notFound: break
            }
        }
        let name = candidates.first?.host ?? address.absoluteString
        throw isCertificateRequired
            ? AppleTVSignInError.clientCertificateRequired(serverName: name)
            : .notFound(address: address.absoluteString)
    }

    /// What an entered address may mean: itself, or either of the two when it does not say how to connect.
    static func candidates(for address: URL) -> [URL] {
        if ["http", "https"].contains(address.scheme?.lowercased()) {
            return address.host == nil ? [] : [address.serverBaseURL()]
        }
        return ["https", "http"]
            .compactMap { URL(string: "\($0)://\(address.absoluteString)") }
            .filter { $0.host != nil }
            .map { $0.serverBaseURL() }
    }

    private func signInTV(to destination: Destination) async throws {
        let details = try OnboardingAuthDetails(baseURL: destination.loginURL)
        details.exceptions = destination.exceptions
        details.clientCertificate = destination.certificate?.login
        details.clientCertificateURLs = destination.addresses
        details.continuesWithoutClientCertificate = true

        state = .loggingIn
        let page = OnboardingAuthLoginViewModel(authDetails: details)
        login = page
        defer { login = nil }
        let code = try await waitForLogin(page)
        login = nil

        state = .sending
        let reply = try await send(offer, PairingGrant(
            serverName: destination.name,
            serverURLs: destination.addresses,
            authorizationCode: code,
            clientID: details.request.client.clientID,
            certificate: destination.certificate.map {
                PairingCertificate(pkcs12: $0.material.p12Data, password: $0.material.password)
            }
        ))
        if let error = AppleTVSignInError(reply, serverName: destination.name) {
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
