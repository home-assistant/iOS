import Foundation
import HAKit
import HAKit_Mocks
@testable import Shared

/// A connection that answers every request the moment it is sent, from `respond`.
///
/// `HAMockConnection` only queues requests and is not open for subclassing, so tests that drive a
/// provider end to end without answering each request by hand need a connection of their own. The
/// answer arrives synchronously, which every `withCheckedContinuation` wrapper around `send`
/// tolerates, so nothing waits on another thread.
final class WidgetStubConnection: HAConnection {
    typealias Responder = (HARequest) -> Result<HAData, HAError>

    weak var delegate: HAConnectionDelegate?
    var configuration = HAConnectionConfiguration(
        connectionInfo: { nil },
        fetchAuthToken: { completion in completion(.success("token")) }
    )
    var state: HAConnectionState = .ready(version: "1.0-stub")
    lazy var caches: HACachesContainer = .init(connection: self)
    var callbackQueue: DispatchQueue = .main

    /// What a subscription delivers the moment it is made: its initial result (nil for none) and
    /// the events that follow, in order.
    typealias SubscriptionResponder = (HARequest) -> (initiated: Result<HAData, HAError>?, events: [HAData])

    private let lock = NSLock()
    private var sentRequests: [HARequest] = []
    private var subscribedRequests: [HARequest] = []
    private var heldCommands: Set<String> = []
    private var heldAnswers: [() -> Void] = []
    private let respond: Responder
    private let subscriptionResponder: SubscriptionResponder
    private let subscriptionQueue: DispatchQueue?

    /// - Parameter subscriptionQueue: Where a subscription's answer is delivered. Nil delivers it from
    ///   inside `subscribe`; a queue delivers it afterwards, for callers such as HAKit's caches that
    ///   subscribe while holding a lock the answer needs.
    init(
        respond: @escaping Responder,
        subscriptions: @escaping SubscriptionResponder = { _ in (nil, []) },
        subscriptionQueue: DispatchQueue? = nil
    ) {
        self.respond = respond
        self.subscriptionResponder = subscriptions
        self.subscriptionQueue = subscriptionQueue
    }

    /// Every subscription made so far, in order.
    var subscriptions: [HARequest] {
        lock.lock()
        defer { lock.unlock() }
        return subscribedRequests
    }

    /// Every request sent so far, in order.
    var sent: [HARequest] {
        lock.lock()
        defer { lock.unlock() }
        return sentRequests
    }

    /// The command or REST path of every request sent so far.
    var sentCommands: [String] {
        sent.map(\.type.command)
    }

    /// Keeps the answers to a command back until ``release()``, as a slow server does.
    func hold(_ command: String) {
        lock.lock()
        defer { lock.unlock() }
        heldCommands.insert(command)
    }

    /// Gives the answers that were kept back, and answers at once again.
    func release() {
        lock.lock()
        let answers = heldAnswers
        heldAnswers = []
        heldCommands = []
        lock.unlock()
        for answer in answers {
            answer()
        }
    }

    func connect() {}

    func disconnect() {}

    @discardableResult
    func send(_ request: HARequest, completion: @escaping RequestCompletion) -> HACancellable {
        lock.lock()
        sentRequests.append(request)
        let isHeld = heldCommands.contains(request.type.command)
        if isHeld {
            heldAnswers.append { [respond] in completion(respond(request)) }
        }
        lock.unlock()
        if !isHeld {
            completion(respond(request))
        }
        return HAMockCancellable {}
    }

    @discardableResult
    func send<T: HADataDecodable>(
        _ request: HATypedRequest<T>,
        completion: @escaping (Swift.Result<T, HAError>) -> Void
    ) -> HACancellable {
        send(request.request) { result in
            switch result {
            case let .success(data):
                do {
                    try completion(.success(T(data: data)))
                } catch {
                    completion(.failure(.underlying(error as NSError)))
                }
            case let .failure(error):
                completion(.failure(error))
            }
        }
    }

    @discardableResult
    func subscribe(to request: HARequest, handler: @escaping SubscriptionHandler) -> HACancellable {
        subscribe(to: request, initiated: { _ in }, handler: handler)
    }

    @discardableResult
    func subscribe(
        to request: HARequest,
        initiated: @escaping SubscriptionInitiatedHandler,
        handler: @escaping SubscriptionHandler
    ) -> HACancellable {
        lock.lock()
        subscribedRequests.append(request)
        lock.unlock()
        let cancellable = HAMockCancellable {}
        let (result, events) = subscriptionResponder(request)
        let deliver = {
            if let result {
                initiated(result)
            }
            for event in events {
                handler(cancellable, event)
            }
        }
        if let subscriptionQueue {
            subscriptionQueue.async(execute: deliver)
        } else {
            deliver()
        }
        return cancellable
    }

    @discardableResult
    func subscribe<T>(
        to request: HATypedSubscription<T>,
        handler: @escaping (HACancellable, T) -> Void
    ) -> HACancellable {
        subscribe(to: request, initiated: { _ in }, handler: handler)
    }

    @discardableResult
    func subscribe<T>(
        to request: HATypedSubscription<T>,
        initiated: @escaping SubscriptionInitiatedHandler,
        handler: @escaping (HACancellable, T) -> Void
    ) -> HACancellable {
        subscribe(to: request.request, initiated: initiated) { cancellable, data in
            if let value = try? T(data: data) {
                handler(cancellable, value)
            }
        }
    }
}

/// A failure for a request a test did not expect to be sent.
let widgetStubUnexpected: HAError = .internal(debugDescription: "unexpected request")
