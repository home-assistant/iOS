import Foundation
import ObjectMapper
import PromiseKit
import UserNotifications

enum WebhookError: LocalizedError, Equatable, CancellableError {
    case unregisteredIdentifier(handler: String)
    case unexpectedType(given: String, desire: String)
    case unacceptableStatusCode(Int)
    case unmappableValue
    case replaced

    var isCancelled: Bool {
        switch self {
        case .replaced: return true
        default: return false
        }
    }

    var errorDescription: String? {
        switch self {
        case .unregisteredIdentifier:
            return L10n.HaApi.ApiError.unknown
        case let .unexpectedType(given, desire):
            return L10n.HaApi.ApiError.unexpectedType(given, desire)
        case let .unacceptableStatusCode(statusCode):
            return L10n.HaApi.ApiError.unacceptableStatusCode(statusCode)
        case .unmappableValue:
            return L10n.HaApi.ApiError.invalidResponse
        case .replaced:
            // this shouldn't be user-facing
            return "<replaced>"
        }
    }
}

public extension WebhookManager {
    /// The HTTP status code a webhook request was turned down with, when that is why it failed.
    static func unacceptableStatusCode(of error: Error) -> Int? {
        if case let WebhookError.unacceptableStatusCode(statusCode) = error {
            return statusCode
        }
        return nil
    }
}

public class WebhookManager: NSObject {
    public static func isManager(forSessionIdentifier identifier: String) -> Bool {
        identifier.starts(with: baseURLSessionIdentifier)
    }

    private static let baseURLSessionIdentifier = "webhook-"
    private static var currentURLSessionIdentifier: String {
        baseURLSessionIdentifier + Bundle.main.bundleIdentifier!
    }

    private static var currentRegularURLSessionIdentifier: String {
        "non-background"
    }

    var sessionInfos = Set<WebhookSessionInfo>()
    var currentBackgroundSessionInfo: WebhookSessionInfo {
        sessionInfo(forIdentifier: Self.currentURLSessionIdentifier)
    }

    var currentRegularSessionInfo: WebhookSessionInfo {
        sessionInfo(forIdentifier: Self.currentRegularURLSessionIdentifier)
    }

    // must be accessed on appropriate queue
    private let dataQueue: DispatchQueue
    private let dataQueueSpecificKey: DispatchSpecificKey<Bool>
    // underlying queue is the dataQueue
    private let dataOperationQueue: OperationQueue

    private var pendingDataForTask: [TaskKey: Data] = [:] {
        willSet {
            assert(DispatchQueue.getSpecific(key: dataQueueSpecificKey) == true)
        }
    }

    private var resolverForTask: [TaskKey: Resolver<Void>] = [:] {
        willSet {
            assert(DispatchQueue.getSpecific(key: dataQueueSpecificKey) == true)
        }
    }

    private var serverForEphemeralTask: [TaskKey: Server] = [:] {
        willSet {
            assert(DispatchQueue.getSpecific(key: dataQueueSpecificKey) == true)
        }
    }

    private var responseHandlers = [WebhookResponseIdentifier: WebhookResponseHandler.Type]()

    var serverCache = [Identifier<Server>: Server]()

    /// Monotonic generation per Live Activity tag (accessed strictly on `dataQueue`), persisted
    /// across launches so restored background uploads from a prior launch never outrank new ones.
    static let liveActivityGenerationPrefsKey = "liveActivityWebhookGeneration"
    private var liveActivityGenerationByTag: [String: UInt64] = [:]
    private var cancelledLiveActivityGenerationByTag: [String: UInt64] = [:]
    private var nextLiveActivityGeneration: UInt64 = 0
    private var activeLiveActivityTasks: [String: [ActiveLiveActivityTask]] = [:]

    private struct ActiveLiveActivityTask {
        let task: URLSessionTask
        let server: Identifier<Server>
        let generation: UInt64
        let session: WebhookSessionInfo
    }

    // MARK: - Lifecycle

    override init() {
        let specificKey = DispatchSpecificKey<Bool>()
        let underlyingQueue = DispatchQueue(label: "webhookmanager-data")
        underlyingQueue.setSpecific(key: specificKey, value: true)

        self.dataQueue = underlyingQueue
        self.dataQueueSpecificKey = specificKey
        self.dataOperationQueue = with(OperationQueue()) {
            $0.underlyingQueue = underlyingQueue
        }

        super.init()

        // cause the current sessions to be created
        dataQueue.sync {
            _ = self.currentBackgroundSessionInfo
            _ = self.currentRegularSessionInfo
        }

        register(responseHandler: WebhookResponseUnhandled.self, for: .unhandled)
        register(responseHandler: WebhookResponseLiveActivity.self, for: .liveActivity)
    }

    func register(
        responseHandler: WebhookResponseHandler.Type,
        for identifier: WebhookResponseIdentifier
    ) {
        precondition(responseHandlers[identifier] == nil)
        responseHandlers[identifier] = responseHandler
    }

    private func sessionInfo(for session: URLSession) -> WebhookSessionInfo {
        assert(DispatchQueue.getSpecific(key: dataQueueSpecificKey) == true || Current.isRunningTests)

        guard let identifier = session.configuration.identifier else {
            if let sameSession = sessionInfos.first(where: { $0.session == session }) {
                return sameSession
            }

            Current.Log.error("asked for session \(session) but couldn't identify info for it")
            return currentBackgroundSessionInfo
        }

        return sessionInfo(forIdentifier: identifier)
    }

    private func sessionInfo(forIdentifier identifier: String) -> WebhookSessionInfo {
        assert(DispatchQueue.getSpecific(key: dataQueueSpecificKey) == true || Current.isRunningTests)

        if let sessionInfo = sessionInfos.first(where: { $0.identifier == identifier }) {
            return sessionInfo
        }

        let sessionInfo = WebhookSessionInfo(
            identifier: identifier,
            delegate: self,
            delegateQueue: dataOperationQueue,
            background: identifier != Self.currentRegularURLSessionIdentifier
        )
        sessionInfos.insert(sessionInfo)
        return sessionInfo
    }

    public func handleBackground(for identifier: String, completionHandler: @escaping () -> Void) {
        precondition(Self.isManager(forSessionIdentifier: identifier))
        Current.Log.notify("handleBackground started for \(identifier)")

        dataQueue.async { [dataQueue] in
            let sessionInfo = self.sessionInfo(forIdentifier: identifier)
            Current.Log.info("created or retrieved: \(sessionInfo)")

            // enter before setting finish, in case we had another leave/enter pair set up, we want to prevent notifying
            sessionInfo.eventGroup.enter()
            sessionInfo.setDidFinish {
                // this is wrapped via a block -- rather than being invoked directly -- because iOS 14 (at least b1/b2)
                // sends `urlSessionDidFinishEvents` when it didn't send `handleEventsForBackgroundURLSession`
                sessionInfo.eventGroup.leave()
            }

            sessionInfo.eventGroup.notify(queue: DispatchQueue.main) {
                Current.Log.notify("final completion for \(identifier)")
                completionHandler()
            }

            if self.currentBackgroundSessionInfo != sessionInfo {
                sessionInfo.eventGroup.notify(queue: dataQueue) {
                    Current.Log.info("removing session info \(sessionInfo)")
                    self.sessionInfos.remove(sessionInfo)
                }
            }
        }
    }

    // MARK: - Sending Ephemeral

    public func sendEphemeral(server: Server, request: WebhookRequest) -> Promise<Void> {
        let promise: Promise<Any> = sendEphemeral(server: server, request: request)
        return promise.asVoid()
    }

    public func sendEphemeral<MappableResult: BaseMappable>(
        server: Server,
        request: WebhookRequest,
        overrideURL: URL? = nil
    ) -> Promise<MappableResult> {
        let promise: Promise<Any> = sendEphemeral(server: server, request: request, overrideURL: overrideURL)
        return promise.map {
            if let result = Mapper<MappableResult>().map(JSONObject: $0) {
                return result
            } else {
                throw WebhookError.unmappableValue
            }
        }
    }

    public func sendEphemeral<MappableResult: BaseMappable>(
        server: Server,
        request: WebhookRequest
    ) -> Promise<[MappableResult]> {
        let promise: Promise<Any> = sendEphemeral(server: server, request: request)
        return promise.map {
            if let result = Mapper<MappableResult>(shouldIncludeNilValues: false).mapArray(JSONObject: $0) {
                return result
            } else {
                throw WebhookError.unmappableValue
            }
        }
    }

    public func sendEphemeral<ResponseType>(
        server: Server,
        request: WebhookRequest,
        overrideURL: URL? = nil
    ) -> Promise<ResponseType> {
        var requestURL: URL?

        let promise: Promise<ResponseType> = Current.backgroundTask(
            withName: BackgroundTask.webhookSendEphemeral.rawValue
        ) { [self, dataQueue] _ in
            attemptNetworking {
                firstly {
                    Self.urlRequest(for: request, server: server, baseURL: overrideURL)
                }.get { urlRequest, _ in
                    requestURL = urlRequest.url
                    Current.Log.info("sending to \(server.identifier): \(request)")
                }.then(on: dataQueue) { [self] urlRequest, data -> Promise<(Data, URLResponse)> in
                    let (promise, seal) = Promise<(Data, URLResponse)>.pending()
                    let task = currentRegularSessionInfo.session.uploadTask(
                        with: urlRequest,
                        from: data,
                        completionHandler: { data, response, error in
                            if let data, let response {
                                seal.fulfill((data, response))
                            } else {
                                seal.resolve(nil, error)
                            }
                        }
                    )
                    let taskKey = TaskKey(sessionInfo: currentRegularSessionInfo, task: task)
                    serverForEphemeralTask[taskKey] = server
                    task.resume()
                    return promise.ensure(on: dataQueue) { [self] in
                        serverForEphemeralTask[taskKey] = nil
                    }
                }
            }
        }.then { data, response in
            Promise.value(data).webhookJson(
                on: DispatchQueue.global(qos: .utility),
                server: server,
                statusCode: (response as? HTTPURLResponse)?.statusCode,
                requestURL: response.url,
                secretGetter: { server.info.connection.webhookSecretBytes(version: server.info.version) }
            )
        }.map { possible in
            if let value = possible as? ResponseType {
                return value
            } else {
                throw WebhookError.unexpectedType(
                    given: String(describing: type(of: possible)),
                    desire: String(describing: ResponseType.self)
                )
            }
        }.tap { result in
            switch result {
            case let .fulfilled(response):
                Current.Log.info(
                    "got successful response from \(server.identifier) for \(request.type): " +
                        "\(LogRedaction.redactValues(in: response))"
                )
            case let .rejected(error):
                Current.Log.error("got failure from \(server.identifier) for \(request.type): \(error)")
            }
        }

        return promise.recover { [self] error -> Promise<ResponseType> in
            guard overrideURL == nil,
                  let requestURL,
                  requestURL == server.info.connection.cloudhookURL,
                  Self.isCloudhookUnavailable(error) else {
                throw error
            }

            return sendEphemeralBypassingCloudhook(server: server, request: request, cloudhookError: error)
        }
    }

    /// Whether the cloudhook turned a request away without it reaching Home Assistant: 503 when the
    /// cloud subscription expired or the account signed out, 404 when Home Assistant Link doesn't
    /// know the cloudhook. Home Assistant itself never answers a webhook with either.
    static func isCloudhookUnavailable(_ error: Error) -> Bool {
        switch error as? WebhookError {
        case .unacceptableStatusCode(404), .unacceptableStatusCode(503):
            return true
        default:
            return false
        }
    }

    /// Resends a request the cloudhook turned away to the server's active URL, the webhook URL the
    /// app would use without Home Assistant Link. When that fails too, the cloudhook's error is what
    /// the caller sees, so handling built on it (such as re-registering on a 404) is unchanged.
    private func sendEphemeralBypassingCloudhook<ResponseType>(
        server: Server,
        request: WebhookRequest,
        cloudhookError: Error
    ) -> Promise<ResponseType> {
        Promise<URL?> { seal in
            Task {
                await seal.fulfill(server.activeURL())
            }
        }.then { [self] activeURL -> Promise<ResponseType> in
            guard let activeURL else {
                Current.Log.error("Not retrying \(request.type) without the cloudhook, no active URL")
                throw cloudhookError
            }

            Current.clientEventStore.addEvent(ClientEvent(
                text: "Retrying with active URL - \(LogRedaction.redactHost(of: activeURL))",
                type: .networkRequest
            ))

            let fallback: Promise<ResponseType> = sendEphemeral(
                server: server,
                request: request,
                overrideURL: activeURL
            )
            return fallback.recover { _ -> Promise<ResponseType> in
                throw cloudhookError
            }
        }
    }

    // MARK: - Sending Persistent

    public func send(
        identifier: WebhookResponseIdentifier = .unhandled,
        server: Server,
        request: WebhookRequest
    ) -> Promise<Void> {
        if let held = heldBack(request, to: server) {
            return held
        }

        return firstly {
            Promise<URL?> { seal in
                Task {
                    await seal.fulfill(server.webhookURL())
                }
            }
        }.then(on: dataQueue) { [self] webhookURL -> Promise<Void> in
            let sendBackground: () -> Promise<Void> = { [self] in
                send(
                    on: currentBackgroundSessionInfo,
                    server: server,
                    identifier: identifier,
                    request: request,
                    waitForResponse: true
                )
            }

            if Current.isBackgroundRequestsImmediate() {
                return sendBackground()
            }

            Current.Log.info("in background, choosing to not use background session")
            return sendRegularWithBackgroundFallback(
                server: server,
                identifier: identifier,
                request: request,
                webhookURL: webhookURL
            )
        }
    }

    private func sendRegularWithBackgroundFallback(
        server: Server,
        identifier: WebhookResponseIdentifier,
        request: WebhookRequest,
        webhookURL: URL?,
        generation: UInt64? = nil,
        activityID: String? = nil,
        shouldStart: (() -> Bool)? = nil
    ) -> Promise<Void> {
        let isStillAllowed: () -> Bool = { shouldStart?() ?? true }
        let sendRegular: (URL?) -> Promise<Void> = { [self] url in
            send(
                on: currentRegularSessionInfo,
                server: server,
                identifier: identifier,
                request: request,
                waitForResponse: true,
                webhookURL: url,
                generation: generation,
                activityID: activityID,
                shouldStart: shouldStart
            )
        }
        let sendBackground: (URL?) -> Promise<Void> = { [self] url in
            guard isStillAllowed() else {
                return .init(error: WebhookError.replaced)
            }
            return send(
                on: currentBackgroundSessionInfo,
                server: server,
                identifier: identifier,
                request: request,
                waitForResponse: true,
                webhookURL: url,
                generation: generation,
                activityID: activityID,
                shouldStart: shouldStart
            )
        }

        return sendRegular(webhookURL).recover(on: dataQueue) { [self, dataQueue] error -> Promise<Void> in
            Current.Log.error("immediate webhook send failed: \(error)")
            guard isStillAllowed() else {
                throw WebhookError.replaced
            }
            if error is HomeAssistantAPI.APIError {
                // not worth retrying, since we got a real response that we didn't like
                throw error
            }

            return recoverRegularSendFailure(
                error: error,
                server: server,
                request: request,
                failedURL: webhookURL,
                isStillAllowed: isStillAllowed,
                sendRegular: sendRegular,
                sendBackground: sendBackground,
                dataQueue: dataQueue
            )
        }
    }

    private static func isUnavailableCloudhook(_ url: URL?, for server: Server, error: Error) -> Bool {
        url != nil && url == server.info.connection.cloudhookURL && isCloudhookUnavailable(error)
    }

    private func recoverRegularSendFailure(
        error: Error,
        server: Server,
        request: WebhookRequest,
        failedURL: URL?,
        isStillAllowed: @escaping () -> Bool,
        sendRegular: @escaping (URL?) -> Promise<Void>,
        sendBackground: @escaping (URL?) -> Promise<Void>,
        dataQueue: DispatchQueue
    ) -> Promise<Void> {
        if Self.isUnavailableCloudhook(failedURL, for: server, error: error) {
            return retryViaActiveURLBypassingCloudhook(
                cloudhookError: error,
                server: server,
                request: request,
                skipURL: nil,
                isStillAllowed: isStillAllowed,
                sendRegular: sendRegular,
                sendBackground: sendBackground,
                dataQueue: dataQueue
            )
        }

        guard let failedURL, let remoteURL = Self.remoteWebhookURL(
            for: server,
            unreachableInternalURL: failedURL,
            error: error
        ) else {
            return sendBackground(nil)
        }

        Current.Log.info("internal URL unreachable, retrying \(request.type) with the remote URL")
        Current.clientEventStore.addEvent(ClientEvent(
            text: "Internal URL unreachable, retrying with remote URL",
            type: .networkRequest,
            payload: ["error": LogRedaction.redact(String(describing: error))]
        ))

        return sendRegular(remoteURL).get {
            Current.connectivity.updateLastKnownNetworkState(NetworkState())
        }.recover(on: dataQueue) { [self] remoteError -> Promise<Void> in
            Current.Log.error("remote URL retry failed: \(remoteError)")
            guard isStillAllowed() else {
                throw WebhookError.replaced
            }
            if remoteError is HomeAssistantAPI.APIError {
                throw remoteError
            }
            if Self.isUnavailableCloudhook(remoteURL, for: server, error: remoteError) {
                return retryViaActiveURLBypassingCloudhook(
                    cloudhookError: remoteError,
                    server: server,
                    request: request,
                    skipURL: failedURL,
                    isStillAllowed: isStillAllowed,
                    sendRegular: sendRegular,
                    sendBackground: sendBackground,
                    dataQueue: dataQueue
                )
            }
            return sendBackground(nil)
        }
    }

    private static func nonCloudhookRemoteWebhookURL(for server: Server, excluding skipURL: URL?) -> URL? {
        let connection = server.info.connection
        let remoteBase = connection.useCloud
            ? (connection.address(for: .remoteUI) ?? connection.address(for: .external))
            : connection.address(for: .external)
        guard let url = remoteBase?.appendingPathComponent(connection.webhookPath, isDirectory: false),
              url != skipURL else {
            return nil
        }
        return url
    }

    private func resolveNonCloudhookWebhookURL(
        for server: Server,
        excluding skipURL: URL?,
        on queue: DispatchQueue
    ) -> Promise<URL?> {
        Promise<URL?> { seal in
            Task {
                await seal.fulfill(server.activeURL())
            }
        }.map(on: queue) { activeBase in
            let activeCandidate = activeBase?.appendingPathComponent(
                server.info.connection.webhookPath,
                isDirectory: false
            )
            let nonSkipped = activeCandidate != skipURL ? activeCandidate : nil
            return nonSkipped ?? Self.nonCloudhookRemoteWebhookURL(for: server, excluding: skipURL)
        }
    }

    private func retryViaActiveURLBypassingCloudhook(
        cloudhookError: Error,
        server: Server,
        request: WebhookRequest,
        skipURL: URL?,
        isStillAllowed: @escaping () -> Bool,
        sendRegular: @escaping (URL?) -> Promise<Void>,
        sendBackground: @escaping (URL?) -> Promise<Void>,
        dataQueue: DispatchQueue
    ) -> Promise<Void> {
        resolveNonCloudhookWebhookURL(for: server, excluding: skipURL, on: dataQueue)
            .then(on: dataQueue) { [self] fallbackURL -> Promise<Void> in
                guard isStillAllowed() else {
                    throw WebhookError.replaced
                }
                guard let activeWebhookURL = fallbackURL else {
                    Current.Log.error("Not retrying \(request.type) without the cloudhook, no active URL")
                    throw cloudhookError
                }
                Current.clientEventStore.addEvent(ClientEvent(
                    text: "Retrying \(request.type) with active URL - \(activeWebhookURL.host ?? "")",
                    type: .networkRequest
                ))
                return sendRegular(activeWebhookURL).recover(on: dataQueue) { [self] activeError -> Promise<Void> in
                    guard isStillAllowed() else {
                        throw WebhookError.replaced
                    }
                    if activeError is HomeAssistantAPI.APIError {
                        throw activeError
                    }
                    return resolveNonCloudhookWebhookURL(for: server, excluding: nil, on: dataQueue)
                        .then(on: dataQueue) { refreshedURL in
                            guard isStillAllowed() else {
                                throw WebhookError.replaced
                            }
                            return sendBackground(refreshedURL ?? activeWebhookURL)
                        }
                }
            }
    }

    static let regularSessionTimeout: TimeInterval = 10

    static func remoteWebhookURL(for server: Server, unreachableInternalURL: URL, error: Error) -> URL? {
        guard isUnreachable(error) else { return nil }

        let connection = server.info.connection
        guard let internalURL = connection.address(for: .internal),
              unreachableInternalURL.scheme?.lowercased() == internalURL.scheme?.lowercased(),
              unreachableInternalURL.host?.lowercased() == internalURL.host?.lowercased(),
              unreachableInternalURL.port == internalURL.port else {
            return nil
        }

        if let cloudhookURL = connection.cloudhookURL {
            return cloudhookURL
        }

        let remoteBase: URL?
        if connection.useCloud, let remoteUIURL = connection.address(for: .remoteUI) {
            remoteBase = remoteUIURL
        } else {
            remoteBase = connection.address(for: .external)
        }

        guard let remoteURL = remoteBase?.appendingPathComponent(connection.webhookPath, isDirectory: false),
              remoteURL != unreachableInternalURL else {
            return nil
        }
        return remoteURL
    }

    static func isUnreachable(_ error: Error) -> Bool {
        guard let urlError = error as? URLError else { return false }
        switch urlError.code {
        case .cannotConnectToHost,
             .cannotFindHost,
             .dnsLookupFailed,
             .networkConnectionLost,
             .notConnectedToInternet,
             .timedOut:
            return true
        default:
            return false
        }
    }

    public func sendPassive(
        identifier: WebhookResponseIdentifier = .unhandled,
        server: Server,
        request: WebhookRequest
    ) -> Promise<Void> {
        if let held = heldBack(request, to: server) {
            return held
        }

        let (promise, seal) = Promise<Void>.pending()

        dataQueue.async { [self] in
            send(
                on: currentBackgroundSessionInfo,
                server: server,
                identifier: identifier,
                request: request,
                waitForResponse: false
            )
            .pipe(to: seal.resolve)
        }

        return promise
    }

    /// Advances and persists a strictly increasing generation for `tag`, invalidating any earlier
    /// Live Activity token upload or fallback (including uploads restored from a prior launch).
    public func advanceLiveActivityGeneration(forTag tag: String) -> UInt64 {
        dataQueue.sync {
            let prefs = Current.settingsStore.prefs
            let persisted = (prefs.object(forKey: Self.liveActivityGenerationPrefsKey) as? NSNumber)?.uint64Value ?? 0
            let next = max(nextLiveActivityGeneration, persisted) &+ 1
            nextLiveActivityGeneration = next == 0 ? 1 : next
            prefs.set(NSNumber(value: nextLiveActivityGeneration), forKey: Self.liveActivityGenerationPrefsKey)
            liveActivityGenerationByTag[tag] = nextLiveActivityGeneration
            return nextLiveActivityGeneration
        }
    }

    private func isLiveActivityGenerationCurrent(_ generation: UInt64, forTag tag: String) -> Bool {
        assert(DispatchQueue.getSpecific(key: dataQueueSpecificKey) == true || Current.isRunningTests)
        if let cancelled = cancelledLiveActivityGenerationByTag[tag], generation <= cancelled {
            return false
        }
        guard let current = liveActivityGenerationByTag[tag] else {
            return true
        }
        return current == generation
    }

    /// Sends a Live Activity push token immediately on the bounded regular session regardless of
    /// foreground/background state, falling back to the background session only on transient failure
    /// while `generation` remains current.
    public func sendLiveActivityToken(
        server: Server,
        request: WebhookRequest,
        tag: String,
        generation: UInt64,
        activityID: String? = nil
    ) -> Promise<Void> {
        if let held = heldBack(request, to: server) {
            return held
        }

        let isCurrent: () -> Bool = { [self] in
            isLiveActivityGenerationCurrent(generation, forTag: tag)
        }

        return firstly { () -> Promise<URL?> in
            Promise<URL?> { seal in
                dataQueue.async {
                    guard isCurrent() else {
                        seal.reject(WebhookError.replaced)
                        return
                    }
                    Task {
                        await seal.fulfill(server.webhookURL())
                    }
                }
            }
        }.then(on: dataQueue) { [self] webhookURL -> Promise<Void> in
            guard isCurrent() else {
                return .init(error: WebhookError.replaced)
            }
            return sendRegularWithBackgroundFallback(
                server: server,
                identifier: .liveActivity,
                request: request,
                webhookURL: webhookURL,
                generation: generation,
                activityID: activityID,
                shouldStart: isCurrent
            )
        }
    }

    /// Cancels in-flight or queued Live Activity token uploads for `tag` up to `maxGeneration`
    /// (synchronously for tracked tasks in this process, plus async `getAllTasks` scans for
    /// restored or legacy `.unhandled` uploads) without affecting successor generations.
    public func cancelLiveActivityTokenUploads(forTag tag: String, upToGeneration maxGeneration: UInt64) {
        let cancelMatching = { [self] (session: WebhookSessionInfo, tasks: [URLSessionTask]) in
            for task in tasks {
                guard let persisted = task.webhookPersisted,
                      Self.isCancellableLiveActivityUpload(
                          persisted,
                          forTag: tag,
                          upToGeneration: maxGeneration
                      ) else {
                    continue
                }
                let taskKey = TaskKey(sessionInfo: session, task: task)
                resolverForTask.removeValue(forKey: taskKey)?.reject(WebhookError.replaced)
                task.cancel()
            }
        }
        dataQueue.async { [self] in
            cancelledLiveActivityGenerationByTag[tag] = max(
                cancelledLiveActivityGenerationByTag[tag] ?? 0,
                maxGeneration
            )
            cancelTrackedLiveActivityTasks(forTag: tag, server: nil, upToGeneration: maxGeneration)
            let regular = currentRegularSessionInfo
            let background = currentBackgroundSessionInfo
            regular.session.getAllTasks { [self] tasks in
                dataQueue.async {
                    cancelMatching(regular, tasks)
                }
            }
            background.session.getAllTasks { [self] tasks in
                dataQueue.async {
                    cancelMatching(background, tasks)
                }
            }
        }
    }

    private func cancelTrackedLiveActivityTasks(
        forTag tag: String,
        server: Identifier<Server>?,
        upToGeneration maxGeneration: UInt64
    ) {
        guard var tracked = activeLiveActivityTasks[tag] else { return }
        var remaining: [ActiveLiveActivityTask] = []
        for entry in tracked {
            let serverMatches = server == nil || entry.server == server
            if serverMatches, entry.generation <= maxGeneration {
                let taskKey = TaskKey(sessionInfo: entry.session, task: entry.task)
                resolverForTask.removeValue(forKey: taskKey)?.reject(WebhookError.replaced)
                entry.task.cancel()
            } else {
                remaining.append(entry)
            }
        }
        tracked = remaining
        activeLiveActivityTasks[tag] = tracked.isEmpty ? nil : tracked
    }

    private func trackLiveActivityTask(
        _ task: URLSessionTask,
        sessionInfo: WebhookSessionInfo,
        server: Identifier<Server>,
        identifier: WebhookResponseIdentifier,
        request: WebhookRequest,
        generation: UInt64?
    ) {
        guard identifier == .liveActivity,
              let generation,
              let tag = (request.data as? [String: Any])?["tag"] as? String else { return }
        if generation > 1 {
            cancelTrackedLiveActivityTasks(forTag: tag, server: server, upToGeneration: generation - 1)
        }
        activeLiveActivityTasks[tag, default: []].append(ActiveLiveActivityTask(
            task: task,
            server: server,
            generation: generation,
            session: sessionInfo
        ))
    }

    private func untrackLiveActivityTask(_ task: URLSessionTask, persisted: WebhookPersisted) {
        guard persisted.identifier == .liveActivity,
              let tag = (persisted.request.data as? [String: Any])?["tag"] as? String else { return }
        activeLiveActivityTasks[tag]?.removeAll { $0.task === task }
        if activeLiveActivityTasks[tag]?.isEmpty == true {
            activeLiveActivityTasks[tag] = nil
        }
    }

    private func reconcileBackgroundLiveActivityCompletion(
        sessionInfo: WebhookSessionInfo,
        persisted: WebhookPersisted,
        server: Server
    ) -> Guarantee<Void> {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        guard #available(iOS 17.2, *),
              sessionInfo.isBackground,
              persisted.identifier == .liveActivity,
              let payload = Self.liveActivityTokenPayload(from: persisted.request) else {
            return .value(())
        }
        let isCurrent = persisted.generation.map { isLiveActivityGenerationCurrent($0, forTag: payload.tag) } ?? true
        return LiveActivityRegistry.reconcileBackgroundTokenDelivery(
            tag: payload.tag,
            tokenHex: payload.tokenHex,
            activityID: persisted.activityID,
            isCurrentGeneration: isCurrent,
            server: server
        )
        #else
        return .value(())
        #endif
    }

    #if os(iOS) && !targetEnvironment(macCatalyst)
    @available(iOS 17.2, *)
    private static func liveActivityTokenPayload(from request: WebhookRequest) -> (tag: String, tokenHex: String)? {
        guard request.type == LiveActivityRegistry.webhookTypeToken,
              let data = request.data as? [String: Any],
              let tag = data["tag"] as? String,
              let tokenHex = data["push_token"] as? String else { return nil }
        return (tag, tokenHex)
    }
    #endif

    static func isCancellableLiveActivityUpload(
        _ persisted: WebhookPersisted,
        forTag tag: String,
        upToGeneration maxGeneration: UInt64
    ) -> Bool {
        guard (persisted.request.data as? [String: Any])?["tag"] as? String == tag else {
            return false
        }
        if persisted.identifier == .liveActivity {
            return (persisted.generation ?? 0) <= maxGeneration
        }
        return persisted.identifier == .unhandled
            && persisted.request.type == "live_activity_token"
            && persisted.generation == nil
    }

    private func heldBack(_ request: WebhookRequest, to server: Server) -> Promise<Void>? {
        let ownership = RegistrationOwnership()
        guard ownership.holdsBack(request, to: server) else { return nil }
        Current.Log.info("holding back \(request.type) to \(server.identifier): its registration is another device's")
        ownership.noteHeldBack(by: server)
        return Promise(error: RegistrationOwnershipError.registeredByAnotherDevice)
    }

    private func send(
        on sessionInfo: WebhookSessionInfo,
        server: Server,
        identifier: WebhookResponseIdentifier,
        request: WebhookRequest,
        waitForResponse: Bool,
        webhookURL: URL? = nil,
        generation: UInt64? = nil,
        activityID: String? = nil,
        shouldStart: (() -> Bool)? = nil
    ) -> Promise<Void> {
        guard let handlerType = responseHandlers[identifier] else {
            Current.Log.error("no existing handler for \(identifier), not sending request")
            return .init(error: WebhookError.unregisteredIdentifier(handler: identifier.rawValue))
        }

        let (promise, seal) = Promise<Void>.pending()

        // if we're asked to send on a non-persisted server, we may need to refer back to it
        serverCache[server.identifier] = server

        // wrap this in a background task, but don't let the expiration cause the resolve chain to be aborted
        // this is important because we may be woken up later and asked to continue the same request, even if timed out
        // since, you know, background execution and whatnot
        Current.backgroundTask(withName: BackgroundTask.webhookSend.rawValue) { _ in promise }.cauterize()

        firstly {
            Self.urlRequest(for: request, server: server, webhookURL: webhookURL)
        }.done(on: dataQueue) { urlRequest, data in
            if let shouldStart, !shouldStart() {
                seal.reject(WebhookError.replaced)
                return
            }

            let task: URLSessionUploadTask
            let filesToRemove: [URL]

            if sessionInfo.isBackground {
                let temporaryDirectory = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
                let temporaryFile = temporaryDirectory
                    .appendingPathComponent(UUID().uuidString)
                    .appendingPathExtension("json")
                try data.write(to: temporaryFile)

                task = sessionInfo.session.uploadTask(with: urlRequest, fromFile: temporaryFile)

                filesToRemove = [temporaryFile]
            } else {
                var urlRequest = urlRequest
                urlRequest.timeoutInterval = Self.regularSessionTimeout
                // not writing to disk so we don't have to deal with the cleanup logic across sessions
                task = sessionInfo.session.uploadTask(with: urlRequest, from: data)
                filesToRemove = []
            }

            let persisted = WebhookPersisted(
                server: server.identifier,
                request: request,
                identifier: identifier,
                generation: generation,
                activityID: activityID
            )
            task.webhookPersisted = persisted

            let taskKey = TaskKey(sessionInfo: sessionInfo, task: task)

            self.trackLiveActivityTask(
                task,
                sessionInfo: sessionInfo,
                server: server.identifier,
                identifier: identifier,
                request: request,
                generation: generation
            )

            self.evaluateCancellable(
                by: task,
                type: handlerType,
                persisted: persisted,
                with: promise
            )
            self.resolverForTask[taskKey] = seal
            task.resume()

            Current.Log.info {
                let values = [
                    "\(taskKey)",
                    "server(\(server.identifier))",
                    "type(\(handlerType))",
                    "request(\(persisted.request))",
                ]
                return "starting request: " + values.joined(separator: ", ")
            }

            for file in filesToRemove {
                // the background session takes over ownership of the files, so that code path needs these cleaned up
                try FileManager.default.removeItem(at: file)
            }
        }.catch { error in
            self.invoke(
                sessionInfo: sessionInfo,
                handler: handlerType,
                server: server,
                request: request,
                result: .init(error: error),
                resolver: seal
            )
        }.finally {
            if !waitForResponse {
                seal.fulfill(())
            }
        }

        return promise
    }

    // MARK: - Testing Connection Info

    /// How long the URL check behind Save waits before giving up. The person is looking at a spinner, so an
    /// unreachable address should fail in seconds rather than after the system default of a minute.
    static let sendTestTimeout: TimeInterval = 15

    public func sendTest(server: Server, baseURL: URL) -> Promise<Void> {
        firstly {
            Self.urlRequest(
                for: .init(type: "get_config", data: [:]),
                server: server,
                baseURL: baseURL
            )
        }.then(on: dataQueue) { [self] urlRequest, data -> Promise<(Data, URLResponse)> in
            var urlRequest = urlRequest
            urlRequest.timeoutInterval = Self.sendTestTimeout
            let (promise, seal) = Promise<(Data, URLResponse)>.pending()
            let task = currentRegularSessionInfo.session.uploadTask(
                with: urlRequest,
                from: data,
                completionHandler: { data, response, error in
                    if let data, let response {
                        seal.fulfill((data, response))
                    } else {
                        seal.resolve(nil, error)
                    }
                }
            )
            let taskKey = TaskKey(sessionInfo: currentRegularSessionInfo, task: task)
            serverForEphemeralTask[taskKey] = server
            task.resume()
            return promise.ensure(on: dataQueue) { [self] in
                serverForEphemeralTask[taskKey] = nil
            }
        }.then { data, response in
            Promise.value(data).webhookJson(
                on: DispatchQueue.global(qos: .utility),
                server: server,
                statusCode: (response as? HTTPURLResponse)?.statusCode,
                requestURL: response.url,
                secretGetter: { server.info.connection.webhookSecretBytes(version: server.info.version) }
            )
        }.asVoid()
    }

    // MARK: - Private

    private func evaluateCancellable(
        by newTask: URLSessionTask,
        type newType: WebhookResponseHandler.Type,
        persisted newPersisted: WebhookPersisted,
        with newPromise: Promise<Void>
    ) {
        let evaluate = { [self] (session: WebhookSessionInfo, tasks: [URLSessionTask]) in
            tasks.filter { thisTask in
                guard let (thisType, thisPersisted) = responseInfo(from: thisTask) else {
                    if session.isBackground {
                        // only some requests on the regular session have info, ephemeral tasks do not for example
                        // all requests on the background session have persistence info
                        Current.Log.error("cancelling request without persistence info: \(thisTask)")
                        thisTask.cancel()
                    }

                    return false
                }

                guard thisTask != newTask else {
                    return false
                }
                return Self.shouldReplaceTask(
                    newType: newType,
                    newPersisted: newPersisted,
                    thisType: thisType,
                    thisPersisted: thisPersisted
                )
            }.forEach { existingTask in
                let taskKey = TaskKey(sessionInfo: session, task: existingTask)
                if let existingResolver = resolverForTask[taskKey] {
                    existingResolver.reject(WebhookError.replaced)
                }
                existingTask.cancel()
            }
        }

        currentRegularSessionInfo.session.getAllTasks { [self] tasks in
            dataQueue.async { [self] in
                evaluate(currentRegularSessionInfo, tasks)
            }
        }
        currentBackgroundSessionInfo.session.getAllTasks { [self] tasks in
            dataQueue.async { [self] in
                evaluate(currentBackgroundSessionInfo, tasks)
            }
        }
    }

    static func shouldReplaceTask(
        newType: WebhookResponseHandler.Type,
        newPersisted: WebhookPersisted,
        thisType: WebhookResponseHandler.Type,
        thisPersisted: WebhookPersisted
    ) -> Bool {
        guard newPersisted.server == thisPersisted.server else {
            return false
        }

        if thisType == newType {
            if let newGeneration = newPersisted.generation,
               (thisPersisted.generation ?? 0) >= newGeneration {
                return false
            }
            return newType.shouldReplace(request: newPersisted.request, with: thisPersisted.request)
        }

        if newPersisted.identifier == .liveActivity,
           thisPersisted.identifier == .unhandled,
           thisPersisted.request.type == "live_activity_token",
           thisPersisted.generation == nil {
            return WebhookResponseLiveActivity.shouldReplace(
                request: newPersisted.request,
                with: thisPersisted.request
            )
        }

        return false
    }

    private static func urlRequest(
        for request: WebhookRequest,
        server: Server,
        baseURL: URL? = nil,
        webhookURL resolvedWebhookURL: URL? = nil
    ) -> Promise<(URLRequest, Data)> {
        Promise { seal in
            Task {
                do {
                    let webhookURL: URL

                    if let resolvedWebhookURL {
                        webhookURL = resolvedWebhookURL
                    } else if let baseURL {
                        webhookURL = baseURL.appendingPathComponent(
                            server.info.connection.webhookPath,
                            isDirectory: false
                        )
                    } else if let url = await server.webhookURL() {
                        webhookURL = url
                    } else {
                        seal.resolve(.rejected(ServerConnectionError.noActiveURL(server.info.name)))
                        return
                    }

                    var urlRequest = try URLRequest(url: webhookURL, method: .post)
                    urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

                    let jsonObject = Mapper<WebhookRequest>(context: WebhookRequestContext.server(server))
                        .toJSON(request)
                    let data = try JSONSerialization.data(withJSONObject: jsonObject, options: [.sortedKeys])

                    // httpBody is ignored by URLSession but is made available in tests
                    urlRequest.httpBody = data

                    seal.fulfill((urlRequest, data))
                } catch {
                    seal.reject(error)
                }
            }
        }
    }

    private func handle(result: WebhookResponseHandlerResult) {
        if let notification = result.notification {
            UNUserNotificationCenter.current().add(notification) { error in
                if let error {
                    Current.Log.error("failed to add notification for result \(result): \(error)")
                }
            }
        }
    }

    private func responseInfo(from task: URLSessionTask) -> (WebhookResponseHandler.Type, WebhookPersisted)? {
        guard let persisted = task.webhookPersisted else {
            Current.Log.error("no persisted info for \(task) \(task.taskDescription ?? "(nil)")")
            return nil
        }

        guard let handlerType = responseHandlers[persisted.identifier] else {
            Current.Log.error("unknown response identifier \(persisted.identifier) for \(task)")
            return nil
        }

        return (handlerType, persisted)
    }
}

extension WebhookManager: URLSessionDelegate {
    public func urlSessionDidFinishEvents(forBackgroundURLSession session: URLSession) {
        Current.Log.notify("event delivery ended")
        sessionInfo(for: session).fireDidFinish()
    }
}

extension WebhookManager: URLSessionDataDelegate, URLSessionTaskDelegate {
    private func server(for persisted: WebhookPersisted) -> Server? {
        serverCache[persisted.server] ?? Current.servers.server(for: persisted.server)
    }

    public func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        let potentialServer: Server?

        if let (_, persisted) = responseInfo(from: task), let server = server(for: persisted) {
            potentialServer = server
        } else {
            let taskKey = TaskKey(sessionInfo: sessionInfo(for: session), task: task)
            potentialServer = serverForEphemeralTask[taskKey]
        }

        if let server = potentialServer {
            let result = server.info.connection.evaluate(challenge)
            completionHandler(result.0, result.1)
        } else {
            Current.Log.error("couldn't locate server for \(task)")
            completionHandler(.performDefaultHandling, nil)
        }
    }

    public func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        let taskKey = TaskKey(sessionInfo: sessionInfo(for: session), task: dataTask)
        pendingDataForTask[taskKey, default: Data()].append(data)
    }

    private func responseData(for taskKey: TaskKey, statusCode: Int?) -> Data? {
        let data = pendingDataForTask.removeValue(forKey: taskKey)
        if let data {
            return data
        }
        return (statusCode ?? 0) >= 400 ? Data() : nil
    }

    private func scheduleBackgroundReconciliationIfNeeded(
        sessionInfo: WebhookSessionInfo,
        persisted: WebhookPersisted,
        server: Server,
        result: Promise<Any>
    ) {
        guard sessionInfo.isBackground, persisted.identifier == .liveActivity else { return }
        sessionInfo.eventGroup.enter()
        result.done(on: dataQueue) { [self] _ in
            // Persist acknowledgement / pending dismissal synchronously before leaving `eventGroup`
            // without holding the background URLSession completion handler open for dismissal retries.
            _ = reconcileBackgroundLiveActivityCompletion(
                sessionInfo: sessionInfo,
                persisted: persisted,
                server: server
            )
        }.ensure {
            sessionInfo.eventGroup.leave()
        }.cauterize()
    }

    public func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        let sessionInfo = sessionInfo(for: session)
        let taskKey = TaskKey(sessionInfo: sessionInfo, task: task)
        let statusCode = (task.response as? HTTPURLResponse)?.statusCode

        guard error?.isCancelled != true else {
            Current.Log.info("ignoring cancelled task \(taskKey)")
            pendingDataForTask.removeValue(forKey: taskKey)
            if let persisted = task.webhookPersisted {
                untrackLiveActivityTask(task, persisted: persisted)
            }
            return
        }

        // dispatch
        if let (handlerType, persisted) = responseInfo(from: task),
           let server = server(for: persisted) {
            let result = Promise<Data?> { seal in
                seal.resolve(error, self.responseData(for: taskKey, statusCode: statusCode))
            }.webhookJson(
                on: DispatchQueue.global(qos: .utility),
                server: server,
                statusCode: statusCode,
                requestURL: task.response?.url,
                secretGetter: { server.info.connection.webhookSecretBytes(version: server.info.version) }
            )

            untrackLiveActivityTask(task, persisted: persisted)

            // logging
            result.done(on: dataQueue) { body in
                Current.Log.info {
                    let values = [
                        "\(taskKey)",
                        "type(\(handlerType))",
                        "server(\(server.identifier))",
                        "request(\(persisted.request))",
                        "statusCode(\(statusCode.flatMap { String(describing: $0) } ?? "none"))",
                        "body(\(LogRedaction.redactValues(in: body)))",
                    ]

                    return "got response: " + values.joined(separator: ", ")
                }
            }.catch { error in
                Current.Log.error("failed request to \(server.identifier) for \(handlerType): \(error)")
            }

            scheduleBackgroundReconciliationIfNeeded(
                sessionInfo: sessionInfo,
                persisted: persisted,
                server: server,
                result: result
            )

            invoke(
                sessionInfo: sessionInfo,
                handler: handlerType,
                server: server,
                request: persisted.request,
                result: result,
                resolver: resolverForTask[taskKey]
            )

            resolverForTask.removeValue(forKey: taskKey)
        } else {
            Current.Log.notify("no handler for background task")
            Current.Log.error("couldn't find appropriate handler for \(task)")
        }
    }

    private func invoke(
        sessionInfo: WebhookSessionInfo,
        handler handlerType: WebhookResponseHandler.Type,
        server: Server,
        request: WebhookRequest,
        result: Promise<Any>,
        resolver: Resolver<Void>?
    ) {
        Current.Log.notify("starting \(request.type) to \(server.identifier) (\(handlerType))")
        sessionInfo.eventGroup.enter()

        Current.backgroundTask(withName: BackgroundTask.webhookInvoke.rawValue) { _ -> Promise<Void> in
            guard let api = Current.api(for: server) else {
                let error = HomeAssistantAPI.APIError.noAPIAvailable
                resolver?.reject(error)
                sessionInfo.eventGroup.leave()
                return .init(error: error)
            }
            let handler = handlerType.init(api: api)
            let handlerPromise = firstly {
                handler.handle(request: .value(request), result: result)
            }.done { [weak self] result in
                // keep the handler around until it finishes
                withExtendedLifetime(handler) {
                    self?.handle(result: result)
                }
            }

            return firstly {
                when(fulfilled: [handlerPromise.asVoid(), result.asVoid()])
            }.tap {
                resolver?.resolve($0)
            }.ensure {
                Current.Log.notify("finished \(request.type) to \(server.identifier) \(handlerType)")
                sessionInfo.eventGroup.leave()
            }
        }.cauterize()
    }
}

class WebhookSessionInfo: CustomStringConvertible, Hashable {
    let identifier: String
    let eventGroup: DispatchGroup
    let session: URLSession
    let isBackground: Bool
    private var pendingDidFinishHandler: (() -> Void)?
    private var didFinishWithoutPendingHandler = false

    var description: String {
        "sessionInfo(identifier: \(identifier))"
    }

    func setDidFinish(_ block: @escaping () -> Void) {
        pendingDidFinishHandler?()
        pendingDidFinishHandler = block

        if didFinishWithoutPendingHandler {
            // finish already occurred. this likely means we were already in memory when the system informed us.
            // the app/extension delegate methods asking us to complete may have occurred _after_ since they jump queues
            fireDidFinish()
        }
    }

    func fireDidFinish() {
        if let existingHandler = pendingDidFinishHandler {
            existingHandler()
            pendingDidFinishHandler = nil
            didFinishWithoutPendingHandler = false
        } else {
            didFinishWithoutPendingHandler = true
        }
    }

    init(
        identifier: String,
        delegate: URLSessionDelegate,
        delegateQueue: OperationQueue,
        background: Bool
    ) {
        let configuration: URLSessionConfiguration = {
            let configuration: URLSessionConfiguration

            if NSClassFromString("XCTest") != nil {
                // ^ cannot reference Current here because we're being created inside Current as it is made
                // we cannot mock http requests in a background session, so this code path has to differ
                configuration = .ephemeral
            } else if background {
                configuration = .background(withIdentifier: identifier)
            } else {
                configuration = .ephemeral
            }

            return with(configuration) {
                $0.sharedContainerIdentifier = AppConstants.AppGroupID
                $0.httpCookieStorage = nil
                $0.httpCookieAcceptPolicy = .never
                $0.httpShouldSetCookies = false
                $0.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData

                $0.httpAdditionalHeaders = [
                    "User-Agent": HomeAssistantAPI.userAgent,
                ]

                // how long should this request be retried in the background?
                // default is 7days, but our background requests do not need to live that long
                let timeout = Measurement<UnitDuration>(value: 2, unit: .hours)
                $0.timeoutIntervalForResource = timeout.converted(to: .seconds).value
            }
        }()

        self.isBackground = background
        self.identifier = identifier
        self.session = URLSession(configuration: configuration, delegate: delegate, delegateQueue: delegateQueue)
        self.eventGroup = DispatchGroup()

        session.getAllTasks { tasks in
            Current.Log.info("\(identifier) initial tasks: \(tasks.map(\.taskIdentifier))")
        }
    }

    static func == (lhs: WebhookSessionInfo, rhs: WebhookSessionInfo) -> Bool {
        lhs.identifier == rhs.identifier
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(identifier)
    }
}

private struct TaskKey: Hashable, CustomStringConvertible {
    private let sessionIdentifier: String
    private let taskIdentifier: Int

    init(sessionInfo: WebhookSessionInfo, task: URLSessionTask) {
        self.sessionIdentifier = sessionInfo.identifier
        self.taskIdentifier = task.taskIdentifier
    }

    var description: String {
        "taskKey(session: \(sessionIdentifier), task: \(taskIdentifier))"
    }
}
