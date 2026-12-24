import Foundation
import HAKit
import Shared

extension DashboardServerConnection {
    /// Subscribes to something that does what it is sent for: unlike ``subscribe(to:data:failed:handler:)``
    /// it is sent once, and not again when the connection comes back. A pipeline's run acts on the
    /// sentence it is given, which a second subscription would have it do twice.
    ///
    /// - Parameters:
    ///   - failed: called when the server refuses the subscription, with its error.
    ///   - lost: called when the connection drops, which HAKit does not say: nothing more comes.
    /// - Returns: what cancels it, which unsubscribes from the main actor whatever thread asks.
    func subscribeOnce(
        to subscription: DashboardServerSubscription,
        data: [String: Any],
        failed: @escaping @MainActor (HAError) -> Void,
        lost: @escaping @MainActor () -> Void,
        handler: @escaping @MainActor (HADashboardValue) -> Void
    ) -> HACancellable {
        let token = connection.subscribe(
            to: HARequest(type: .webSocket(subscription.rawValue), data: data, shouldRetry: false),
            initiated: { result in
                guard case let .failure(error) = result else {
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
        return MainActorCancellable(token: DashboardOneTimeSubscription(
            token: token,
            connection: connection,
            lost: lost
        ))
    }
}
