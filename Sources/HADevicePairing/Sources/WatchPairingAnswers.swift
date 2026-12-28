import Foundation

/// Has the watch sign in once with each authorization code, however often the phone sends it.
///
/// The phone sends it again when no answer came, which may be because the wrist went down after the watch had
/// signed in. A code works once, so a second try with it would be refused.
public actor WatchPairingAnswers {
    private var signIns: [String: Task<PairingReply, Never>] = [:]

    public init() {}

    /// What `handler` says to the grant, or said to it before. A server that was not reached is tried again.
    public func reply(
        to grant: WatchPairingGrant,
        with handler: @escaping WatchPairingReceiver.Handler
    ) async -> PairingReply {
        if let signIn = signIns[grant.authorizationCode] {
            return await signIn.value
        }
        let signIn = Task { await handler(grant) }
        signIns[grant.authorizationCode] = signIn
        let reply = await signIn.value
        if reply == .serverUnreachable {
            signIns[grant.authorizationCode] = nil
        }
        return reply
    }
}
