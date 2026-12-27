import Foundation
import HAKit
import HAKit_Mocks
@testable import Shared

/// A connection that answers each request the moment it is sent, from `respond`, and keeps every
/// subscription's handler so that a test can send it events later with ``emit(_:to:where:)``.
///
/// The native home subscribes to the states, the registries' events and the config flows when it
/// starts, and reads everything else with single commands: this is the server it talks to in tests.
final class NativeHomeStubConnection: HAConnection {
    typealias Responder = (HARequest) -> Result<HAData, HAError>

    private struct Subscription {
        let request: HARequest
        let token: HAMockCancellable
        let handler: SubscriptionHandler
    }

    weak var delegate: HAConnectionDelegate?
    var configuration = HAConnectionConfiguration(
        connectionInfo: { nil },
        fetchAuthToken: { completion in completion(.success("token")) }
    )
    var state: HAConnectionState = .ready(version: "1.0-stub")
    lazy var caches: HACachesContainer = .init(connection: self)
    var callbackQueue: DispatchQueue = .main

    private let lock = NSLock()
    private var sentRequests: [HARequest] = []
    private var activeSubscriptions: [Subscription] = []
    private var cancelledCount = 0
    var respond: Responder
    /// The commands of the subscriptions the server refuses.
    var refusedSubscriptions: Set<String> = []
    /// The commands whose answers are kept back, as they were when asked, until ``releaseAnswers()``.
    var heldCommands: Set<String> = []
    private(set) var heldAnswers: [() -> Void] = []

    init(respond: @escaping Responder) {
        self.respond = respond
    }

    /// Every request sent so far, in order.
    var sent: [HARequest] {
        lock.lock()
        defer { lock.unlock() }
        return sentRequests
    }

    /// The command of every request sent so far.
    var sentCommands: [String] {
        sent.map(\.type.command)
    }

    /// The command of every subscription made so far, in order.
    var subscribedCommands: [String] {
        lock.lock()
        defer { lock.unlock() }
        return activeSubscriptions.map(\.request.type.command)
    }

    /// How many subscriptions were cancelled.
    var cancelled: Int {
        lock.lock()
        defer { lock.unlock() }
        return cancelledCount
    }

    /// Sends an event to every subscription to `command` whose data matches.
    ///
    /// - Returns: how many subscriptions it reached.
    @discardableResult
    func emit(
        _ event: HAData,
        to command: String,
        where matches: ([String: Any]) -> Bool = { _ in true }
    ) -> Int {
        lock.lock()
        let targets = activeSubscriptions.filter { $0.request.type.command == command && matches($0.request.data) }
        lock.unlock()
        for target in targets {
            target.handler(target.token, event)
        }
        return targets.count
    }

    /// Sends the answers that were kept back, and keeps back no more.
    func releaseAnswers() {
        heldCommands = []
        let answers = heldAnswers
        heldAnswers = []
        answers.forEach { $0() }
    }

    func connect() {}

    func disconnect() {}

    @discardableResult
    func send(_ request: HARequest, completion: @escaping RequestCompletion) -> HACancellable {
        lock.lock()
        sentRequests.append(request)
        lock.unlock()
        let answer = respond(request)
        if heldCommands.contains(request.type.command) {
            heldAnswers.append { completion(answer) }
        } else {
            completion(answer)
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
        let token = HAMockCancellable { [weak self] in
            guard let self else {
                return
            }
            lock.lock()
            cancelledCount += 1
            lock.unlock()
        }
        lock.lock()
        activeSubscriptions.append(Subscription(request: request, token: token, handler: handler))
        lock.unlock()
        if refusedSubscriptions.contains(request.type.command) {
            initiated(.failure(.internal(debugDescription: "refused \(request.type.command)")))
        }
        return token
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
