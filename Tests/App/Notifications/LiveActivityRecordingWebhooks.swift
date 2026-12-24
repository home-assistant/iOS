import Foundation
import PromiseKit
@testable import Shared

/// Records the Live Activity webhooks the registry sends instead of sending them, and confirms each one.
final class LiveActivityRecordingWebhooks: WebhookManager, @unchecked Sendable {
    struct Sent: Equatable {
        let passive: Bool
        let server: Identifier<Server>
        let type: String
        let tag: String?
        let pushToken: String?
    }

    struct Cancellation {
        let identifier: WebhookResponseIdentifier
        let predicate: (WebhookRequest) -> Bool
    }

    private let lock = NSLock()
    private var recorded: [Sent] = []
    private var cancellations: [Cancellation] = []
    private var _sendError: (any Error)?

    var sendError: (any Error)? {
        get {
            lock.lock()
            defer { lock.unlock() }
            return _sendError
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            _sendError = newValue
        }
    }

    var sent: [Sent] {
        lock.lock()
        defer { lock.unlock() }
        return recorded
    }

    func didCancel(identifier: WebhookResponseIdentifier, forTag tag: String) -> Bool {
        let probe = WebhookRequest(type: "live_activity_token", data: ["tag": tag])
        lock.lock()
        let copy = cancellations
        lock.unlock()
        return copy.contains { $0.identifier == identifier && $0.predicate(probe) }
    }

    override func send(
        identifier: WebhookResponseIdentifier = .unhandled,
        server: Server,
        request: WebhookRequest
    ) -> Promise<Void> {
        record(passive: false, server: server, request: request)
        if let error = sendError {
            return .init(error: error)
        }
        return .value(())
    }

    override func cancelPending(
        identifier: WebhookResponseIdentifier,
        matching predicate: @escaping (WebhookRequest) -> Bool
    ) {
        lock.lock()
        cancellations.append(Cancellation(identifier: identifier, predicate: predicate))
        lock.unlock()
    }

    override func sendPassive(
        identifier: WebhookResponseIdentifier = .unhandled,
        server: Server,
        request: WebhookRequest
    ) -> Promise<Void> {
        record(passive: true, server: server, request: request)
        return .value(())
    }

    override func sendEphemeral(server: Server, request: WebhookRequest) -> Promise<Void> {
        record(passive: false, server: server, request: request)
        return .value(())
    }

    override func sendEphemeral<ResponseType>(
        server: Server,
        request: WebhookRequest,
        overrideURL: URL? = nil
    ) -> Promise<ResponseType> {
        record(passive: false, server: server, request: request)
        guard let value = () as? ResponseType else { return .init(error: PMKError.badInput) }
        return .value(value)
    }

    private func record(passive: Bool, server: Server, request: WebhookRequest) {
        let data = request.data as? [String: Any]
        lock.lock()
        recorded.append(Sent(
            passive: passive,
            server: server.identifier,
            type: request.type,
            tag: data?["tag"] as? String,
            pushToken: data?["push_token"] as? String
        ))
        lock.unlock()
    }
}
