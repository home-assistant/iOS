import Foundation
import os
import Shared

/// Takes a sign-in to the paired watch, over the link the two devices have, and brings the answer back.
enum AppleWatchSignInLink {
    /// The watch signs in to the server before it answers.
    private static let timeout: TimeInterval = 45

    /// - Throws: ``AppleWatchSignInError``.
    static func exchange(
        _ message: Data,
        over communicator: WatchConnectivityManager = Communicator.shared
    ) async throws -> Data {
        let answer: WatchSignInPayload? = try await withCheckedThrowingContinuation { continuation in
            // An answer can still come after the wait for it was given up.
            let pending = OSAllocatedUnfairLock<CheckedContinuation<WatchSignInPayload?, Error>?>(
                initialState: continuation
            )
            func finish(_ result: Swift.Result<WatchSignInPayload?, Error>) {
                pending.withLock { continuation in
                    defer { continuation = nil }
                    return continuation
                }?.resume(with: result)
            }
            communicator.send(
                .init(
                    identifier: InteractiveImmediateMessages.watchSignIn.rawValue,
                    content: WatchSignInPayload.sealed(message).content,
                    reply: { finish(.success(WatchSignInPayload(content: $0.content))) }
                ),
                timeout: timeout,
                priority: .userAction,
                errorHandler: { error in
                    Current.Log.error("The watch was not reached for its sign-in: \(error)")
                    finish(.failure(AppleWatchSignInError.unreachable))
                }
            )
        }
        switch answer {
        case let .sealed(data): return data
        case let .failure(failure): throw AppleWatchSignInError(failure)
        // A watch app that does not know the message.
        case nil: throw AppleWatchSignInError.updateRequired
        }
    }
}
