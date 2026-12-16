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

    private let lock = NSLock()
    private var recorded: [Sent] = []

    var sent: [Sent] {
        lock.lock()
        defer { lock.unlock() }
        return recorded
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
