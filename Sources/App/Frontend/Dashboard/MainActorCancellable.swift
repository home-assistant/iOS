import Foundation
import HAKit

/// Cancels a subscription from the main actor, whichever thread asks.
///
/// Cancelling an active subscription sends `unsubscribe_events`, and HAKit numbers its messages as
/// they are sent: a cancellation from a stream's termination, on another thread, could race a
/// request from the main actor and reach the server out of order.
struct MainActorCancellable: HACancellable {
    let token: HACancellable

    func cancel() {
        if Thread.isMainThread {
            token.cancel()
        } else {
            DispatchQueue.main.async { [token] in
                token.cancel()
            }
        }
    }
}
