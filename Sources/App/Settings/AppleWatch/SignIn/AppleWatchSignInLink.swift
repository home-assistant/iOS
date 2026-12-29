import Foundation
import HADevicePairing
import os
import Shared

/// Takes a sign-in to the paired watch, over the link the two devices have, and brings the answer back.
enum AppleWatchSignInLink {
    private static let statesTimeout: TimeInterval = 5

    /// The watch signs in to the server before it answers. One that takes longer than this is asked again, and
    /// answers that with the same sign-in. An older watch would sign in twice, so it is given more time.
    static func timeout(forWatchAt version: Int?) -> TimeInterval {
        (version ?? 0) >= WatchProtocolVersion.repeatedSignInAnswer ? 15 : 45
    }

    /// Signs in the watch that showed the offer.
    static func send(
        _ grant: WatchPairingGrant,
        to offer: WatchPairingOffer,
        over communicator: WatchConnectivityManager = Communicator.shared
    ) async throws -> PairingReply {
        try await WatchPairingSender(offer: offer).send(grant) { try await exchange($0, over: communicator) }
    }

    /// - Throws: ``AppleWatchSignInError``.
    static func exchange(
        _ message: Data,
        over communicator: WatchConnectivityManager = Communicator.shared
    ) async throws -> Data {
        let answer = await ask(
            .watchSignIn,
            content: WatchSignInPayload.sealed(message).content,
            timeout: timeout(forWatchAt: communicator.counterpartProtocolVersion),
            over: communicator
        )
        guard let answer else {
            throw AppleWatchSignInError.unreachable
        }
        switch WatchSignInPayload(content: answer) {
        case let .sealed(data): return data
        case let .failure(failure): throw AppleWatchSignInError(failure)
        // A watch app that does not know the message.
        case nil: throw AppleWatchSignInError.updateRequired
        }
    }

    /// How the watch says it is signed in, as its context has it. `nil` when it does not answer.
    static func states(over communicator: WatchConnectivityManager = Communicator.shared) async -> [String: Any]? {
        let answer = await ask(.watchSignInStates, content: [:], timeout: statesTimeout, over: communicator)
        return answer?[WatchContext.signIn.rawValue] == nil ? nil : answer
    }

    private static func ask(
        _ message: InteractiveImmediateMessages,
        content: [String: Any],
        timeout: TimeInterval,
        over communicator: WatchConnectivityManager
    ) async -> [String: Any]? {
        await withCheckedContinuation { continuation in
            // An answer can still come after the wait for it was given up.
            let pending = OSAllocatedUnfairLock<CheckedContinuation<[String: Any]?, Never>?>(
                uncheckedState: continuation
            )
            func finish(_ answer: [String: Any]?) {
                pending.withLockUnchecked { continuation in
                    defer { continuation = nil }
                    return continuation
                }?.resume(returning: answer)
            }
            communicator.send(
                .init(identifier: message.rawValue, content: content, reply: { finish($0.content) }),
                timeout: timeout,
                priority: .userAction,
                errorHandler: { error in
                    Current.Log.error("The watch did not answer \(message.rawValue): \(error)")
                    finish(nil)
                }
            )
        }
    }
}
