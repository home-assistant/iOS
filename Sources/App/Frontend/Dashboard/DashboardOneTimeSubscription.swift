import Combine
import Foundation
import HAKit

/// A subscription that is not asked for again when the connection comes back, and that says when the
/// connection it was made on is gone: HAKit forgets it then without a word.
@MainActor
final class DashboardOneTimeSubscription: HACancellable {
    private let token: HACancellable
    private let lost: @MainActor () -> Void
    private weak var connection: HAConnection?
    private var observer: AnyCancellable?
    /// One still being opened sends the subscription once it is, unless that fails.
    private var wasReady = false

    /// - Parameter lost: called once, when the connection drops before the subscription is cancelled.
    init(token: HACancellable, connection: HAConnection, lost: @escaping @MainActor () -> Void) {
        self.token = token
        self.connection = connection
        self.lost = lost
        self.wasReady = isReady
        self.observer = NotificationCenter.default
            .publisher(for: HAConnectionState.didTransitionToStateNotification, object: connection)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                MainActor.assumeIsolated {
                    self?.connectionMoved()
                }
            }
    }

    private func connectionMoved() {
        if isReady {
            wasReady = true
        } else if observer != nil, wasReady || isDisconnected {
            observer = nil
            lost()
        }
    }

    /// Called on the main actor, which ``MainActorCancellable`` sees to.
    nonisolated func cancel() {
        MainActor.assumeIsolated {
            observer = nil
            token.cancel()
        }
    }

    private var isReady: Bool {
        if case .ready = connection?.state {
            return true
        }
        return false
    }

    private var isDisconnected: Bool {
        if case .disconnected = connection?.state {
            return true
        }
        return false
    }
}
