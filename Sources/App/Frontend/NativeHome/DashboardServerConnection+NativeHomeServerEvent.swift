import Foundation
import HAKit
import Shared

extension DashboardServerConnection {
    /// Subscribes to an event of the server's event bus, such as a registry having changed.
    func subscribe(to event: NativeHomeServerEvent, handler: @escaping @MainActor () -> Void) -> HACancellable {
        connection.subscribe(to: .events(HAEventType(rawValue: event.rawValue))) { _, _ in
            Task { @MainActor in
                handler()
            }
        }
    }
}
