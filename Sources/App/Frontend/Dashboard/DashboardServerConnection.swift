import Foundation
import HAKit
import Shared

/// What a dashboard follows on a server: the subscriptions that keep sending for as long as it
/// is shown.
///
/// Requests with one reply are not here. Each of those is an App Intent
/// (``DashboardServerAppIntent``); a subscription is a stream, which an intent cannot carry.
///
/// Everything is sent from the main actor. HAKit numbers its messages as they are sent, and the
/// server drops a connection's command whose number is not higher than the one before it, which is
/// what two sends racing from different threads produce.
@MainActor
struct DashboardServerConnection {
    let connection: HAConnection

    /// Subscribes to something that keeps sending messages, again after every reconnection for as
    /// long as it is not cancelled.
    ///
    /// - Parameter failed: called when the server refuses the subscription, with its error.
    /// - Returns: what cancels it, which unsubscribes from the main actor whatever thread asks.
    func subscribe(
        to subscription: DashboardServerSubscription,
        data: [String: Any] = [:],
        failed: (@MainActor (HAError) -> Void)? = nil,
        handler: @escaping @MainActor (HADashboardValue) -> Void
    ) -> HACancellable {
        // Without a retry limit: a dashboard left open keeps following after the network comes back.
        let token = connection.subscribe(
            to: HARequest(type: .webSocket(subscription.rawValue), data: data, retryDuration: nil),
            initiated: { result in
                guard let failed, case let .failure(error) = result else {
                    return
                }
                Task { @MainActor in
                    failed(error)
                }
            },
            handler: { _, data in
                let value = HADashboardValue(data: data)
                Task { @MainActor in
                    handler(value)
                }
            }
        )
        return MainActorCancellable(token: token)
    }
}
