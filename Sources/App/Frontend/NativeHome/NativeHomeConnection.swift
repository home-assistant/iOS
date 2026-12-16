import Foundation
import HAKit
import Shared

/// What the native dashboards follow on a server: the subscriptions that keep sending for as long
/// as a dashboard is shown.
///
/// Requests with one reply are not here. Each of those is an App Intent
/// (``DashboardServerAppIntent``); a subscription is a stream, which an intent cannot carry.
///
/// Everything is sent from the main actor. HAKit numbers its messages as they are sent, and the
/// server drops a connection's command whose number is not higher than the one before it, which is
/// what two sends racing from different threads produce.
@MainActor
struct NativeHomeConnection {
    let connection: HAConnection

    /// Subscribes to something that keeps sending messages.
    func subscribe(
        to subscription: DashboardServerSubscription,
        data: [String: Any] = [:],
        handler: @escaping @MainActor (HADashboardValue) -> Void
    ) -> HACancellable {
        connection.subscribe(to: HARequest(type: .webSocket(subscription.rawValue), data: data)) { _, data in
            let value = HADashboardValue(data: data)
            Task { @MainActor in
                handler(value)
            }
        }
    }

    /// Subscribes to an event of the server's event bus, such as a registry having changed.
    func subscribe(to event: NativeHomeServerEvent, handler: @escaping @MainActor () -> Void) -> HACancellable {
        connection.subscribe(to: .events(HAEventType(rawValue: event.rawValue))) { _, _ in
            Task { @MainActor in
                handler()
            }
        }
    }
}
