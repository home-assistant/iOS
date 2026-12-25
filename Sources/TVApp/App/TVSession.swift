import Foundation
import Shared

/// Whether the TV is signed in, and to what.
@MainActor
final class TVSession: ObservableObject {
    /// The home that is shown, or `nil` for the QR code.
    @Published private(set) var home: TVHomeModel?
    /// Why the TV is back at the QR code, when it was not the user who signed out.
    @Published private(set) var notice: String?

    private let servers: ServerManager

    init(servers: ServerManager = Current.servers) {
        self.servers = servers
        if let server = servers.all.first {
            show(server)
        }
    }

    /// Keeps the server the phone signed the TV in to.
    ///
    /// - Returns: what shows its home, or `nil` when it could not be kept with its client certificate, without
    ///   which it could not be reached at the next launch.
    func keep(_ info: ServerInfo, token: HATokenInfo, certificate: HAClientCertificate? = nil) -> (() -> Void)? {
        let server = servers.add(info, token: token, certificate: certificate)
        guard servers.isCertificateKept(of: server) else {
            let session = server.session()
            servers.remove(server)
            Task { await session.revoke() }
            return nil
        }
        return { [weak self] in
            self?.notice = nil
            self?.show(server)
        }
    }

    /// Ends the session, on the server too, and goes back to the QR code.
    func signOut() {
        guard let home else {
            return
        }
        let session = home.server.session()
        forget(home)
        // The tokens are gone from the TV before the server is asked: it may not answer, and the app may
        // not be there for long.
        servers.remove(home.server)
        Task { await session.revoke() }
    }

    private func show(_ server: Server) {
        let home = TVHomeModel(server: server)
        server.tokens.onReauthenticationRequired = { [weak self, weak home] _ in
            guard let self, let home else {
                return
            }
            forget(home)
            servers.remove(home.server)
            notice = L10n.TvApp.Pairing.signedOut(home.server.info.name)
        }
        self.home = home
    }

    private func forget(_ home: TVHomeModel) {
        home.stop()
        home.forgetArea()
        TVHomeCache.remove(serverId: home.server.identifier.rawValue)
        self.home = nil
    }
}
