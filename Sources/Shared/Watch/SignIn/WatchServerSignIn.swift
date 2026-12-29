import Foundation

/// Signs the watch in to a server it knows, with what the iPhone handed over, and out of it.
public struct WatchServerSignIn: Sendable {
    public enum Outcome: Equatable, Sendable {
        case signedIn
        /// The server did not take the authorization code, which may have expired.
        case refused
        case unreachable
    }

    typealias Exchange = @Sendable (_ code: String, _ server: Server) async throws -> TokenInfo
    typealias Revoke = @Sendable (_ token: TokenInfo, _ server: Server) async throws -> Void

    private let exchange: Exchange
    private let revoke: Revoke

    public init() {
        self.init(
            exchange: { try await AuthenticationAPI(server: $1).token(authorizationCode: $0) },
            revoke: { try await AuthenticationAPI(server: $1).revoke($0) }
        )
    }

    init(exchange: @escaping Exchange, revoke: @escaping Revoke) {
        self.exchange = exchange
        self.revoke = revoke
    }

    public func signIn(to server: Server, authorizationCode: String) async -> Outcome {
        do {
            let token = try await exchange(authorizationCode, server)
            let replaced = server.info.watchSignIn == .own ? server.info.token : nil
            server.keepWatchSession(token)
            // It holds on to the token manager, and with it to what the server said about the old token.
            Current.resetAPICache(for: [server.identifier])
            Current.Log.info("[Sign-in] The watch has a session of its own for \(server.identifier.rawValue)")
            if let replaced {
                await end(replaced, on: server)
            }
            return .signedIn
        } catch let error as AuthenticationAPI.AuthenticationError
            where error.shouldRequireReauthentication {
            Current.Log.error("[Sign-in] The server refused the sign-in: \(error)")
            return .refused
        } catch {
            Current.Log.error("[Sign-in] The server could not be reached: \(error)")
            return .unreachable
        }
    }

    /// Signs out whatever the server says: a session it was not told about ends by itself once unused.
    public func signOut(of server: Server) async {
        let token = server.info.token
        let isOwn = server.info.watchSignIn == .own
        server.signOutWatch()
        Current.resetAPICache(for: [server.identifier])
        // The iPhone's session is not the watch's to end.
        guard isOwn else { return }
        await end(token, on: server)
    }

    private func end(_ token: TokenInfo, on server: Server) async {
        do {
            try await revoke(token, server)
        } catch {
            Current.Log.error("[Sign-in] The server was not told that a session ended: \(error)")
        }
    }
}
