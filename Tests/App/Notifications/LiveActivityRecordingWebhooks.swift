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

    struct Cancellation: Equatable {
        let tag: String
        let upToGeneration: UInt64
    }

    private let lock = NSLock()
    private var recorded: [Sent] = []
    private var cancellations: [Cancellation] = []
    private var nextGeneration: UInt64 = 0
    private var latestGenerationByTag: [String: UInt64] = [:]
    private var _sendError: (any Error)?
    private var _sendHandler: ((Server, WebhookRequest, String, UInt64) -> Promise<Void>)?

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

    var sendHandler: ((Server, WebhookRequest, String, UInt64) -> Promise<Void>)? {
        get {
            lock.lock()
            defer { lock.unlock() }
            return _sendHandler
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            _sendHandler = newValue
        }
    }

    var sent: [Sent] {
        lock.lock()
        defer { lock.unlock() }
        return recorded
    }

    var cancelledLiveActivityUploads: [Cancellation] {
        lock.lock()
        defer { lock.unlock() }
        return cancellations
    }

    override func advanceLiveActivityGeneration(forTag tag: String) -> UInt64 {
        lock.lock()
        defer { lock.unlock() }
        nextGeneration &+= 1
        if nextGeneration == 0 {
            nextGeneration = 1
        }
        latestGenerationByTag[tag] = nextGeneration
        return nextGeneration
    }

    override func sendLiveActivityToken(
        server: Server,
        request: WebhookRequest,
        tag: String,
        generation: UInt64,
        activityID: String? = nil
    ) -> Promise<Void> {
        lock.lock()
        let isCurrent = latestGenerationByTag[tag] == nil || latestGenerationByTag[tag] == generation
        let handler = _sendHandler
        let error = _sendError
        lock.unlock()

        guard isCurrent else {
            return .init(error: WebhookError.replaced)
        }
        record(passive: false, server: server, request: request)
        if let handler {
            return handler(server, request, tag, generation)
        }
        if let error {
            return .init(error: error)
        }
        return .value(())
    }

    override func cancelLiveActivityTokenUploads(forTag tag: String, upToGeneration maxGeneration: UInt64) {
        lock.lock()
        cancellations.append(Cancellation(tag: tag, upToGeneration: maxGeneration))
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
