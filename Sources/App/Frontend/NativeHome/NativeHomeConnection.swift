import Foundation
import HAKit
import Shared

/// The WebSocket commands the native home sends, with their replies as configuration values.
///
/// The home dashboard reads the same registries and settings the web frontend does. Their payloads
/// are parsed by `HADashboardKit` from the shape the server sends them in, so this only carries
/// them.
///
/// Everything is sent from the main actor. HAKit numbers its messages as they are sent, and the
/// server drops a connection's command whose number is not higher than the one before it, which is
/// what two sends racing from different threads produce.
@MainActor
struct NativeHomeConnection {
    let connection: HAConnection

    /// Sends a command and waits for its reply.
    ///
    /// - Returns: `nil` when the server refused the command (it does not know it, or the user may
    ///   not run it) or the task was cancelled.
    func value(_ type: String, data: [String: Any] = [:]) async -> HADashboardValue? {
        let request = NativeHomePendingRequest()
        let reply = await withTaskCancellationHandler {
            await withCheckedContinuation { (continuation: CheckedContinuation<HAData?, Never>) in
                let token = connection.send(HARequest(type: .webSocket(type), data: data)) { result in
                    switch result {
                    case let .success(data):
                        request.finish(with: data)
                    case let .failure(error):
                        Current.Log.info("Native home: \(type) failed: \(error)")
                        request.finish(with: nil)
                    }
                }
                request.adopt(continuation: continuation, token: token)
            }
        } onCancel: {
            request.cancel()
        }
        return reply.map(HADashboardValue.init(data:))
    }

    /// Subscribes to a command that keeps sending messages.
    func subscribe(
        _ type: String,
        data: [String: Any] = [:],
        handler: @escaping @MainActor (HADashboardValue) -> Void
    ) -> HACancellable {
        connection.subscribe(to: HARequest(type: .webSocket(type), data: data)) { _, data in
            let value = HADashboardValue(data: data)
            Task { @MainActor in
                handler(value)
            }
        }
    }

    /// Subscribes to an event of the server's event bus, such as a registry having changed.
    func subscribe(toEvent eventType: String, handler: @escaping @MainActor () -> Void) -> HACancellable {
        connection.subscribe(to: .events(HAEventType(rawValue: eventType))) { _, _ in
            Task { @MainActor in
                handler()
            }
        }
    }

    /// Calls an action.
    func callService(_ call: HADashboardServiceCall) {
        var data: [String: Any] = ["domain": call.domain, "service": call.service]
        if let target = call.target {
            data["target"] = target.anyValue
        }
        if let serviceData = call.data {
            data["service_data"] = serviceData.anyValue
        }
        connection.send(HARequest(type: "call_service", data: data)) { result in
            if case let .failure(error) = result {
                Current.Log.error("Native home: \(call.domain).\(call.service) failed: \(error)")
            }
        }
    }
}
