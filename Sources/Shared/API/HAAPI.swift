import Alamofire
import CoreLocation
import Foundation
import HAKit
import HAKit_PromiseKit
import ObjectMapper
import PromiseKit
import UIKit

public class HomeAssistantAPI {
    public enum APIError: Error, Equatable {
        case managerNotAvailable
        case invalidResponse
        case cantBuildURL
        case notConfigured
        case updateNotPossible
        case mobileAppComponentNotLoaded
        case mustUpgradeHomeAssistant(current: Version, minimum: Version)
        case noAPIAvailable
        case unknown
    }

    struct TokenFetchFailure: LocalizedError {
        let underlyingType: String
        let shouldDisconnectPermanently: Bool

        var errorDescription: String? {
            "Token fetch failed (\(underlyingType))"
        }
    }

    static func tokenFetchFailure(from error: Error) -> TokenFetchFailure {
        let errorType = String(reflecting: type(of: error))
        let errorDescription = String(describing: error)
        let underlyingInfo = "\(errorType): \(errorDescription)"

        // The server's own 400...403, and the same verdict reached without asking it again: once the
        // token manager has a refusal on file it stops sending the credentials, so a reconnect loop
        // would spin forever on a token fetch that can only fail until the user logs back in.
        let isPermanent = error.authenticationAPIError?.shouldRequireReauthentication == true
            || (error as? TokenManager.TokenError) == .reauthenticationRequired

        return TokenFetchFailure(
            underlyingType: underlyingInfo,
            shouldDisconnectPermanently: isPermanent
        )
    }

    public static let didConnectNotification = Notification.Name(rawValue: "HomeAssistantAPIConnected")
    public static let serverVersionDidChangeNotification =
        Notification.Name(rawValue: "HomeAssistantServerVersionDidChange")

    public private(set) var manager: Alamofire.Session!
    public static let unauthenticatedManager: Alamofire.Session = configureSessionManager()
    private let serverUnauthenticatedManager: Alamofire.Session

    public let tokenManager: TokenManager
    /// Fixed for the lifetime of the API: the token manager, the websocket's connection-info and
    /// token closures and the request adapters all capture this instance at init, so swapping it
    /// afterwards would only change what this property reports. Build a new API instead.
    public let server: Server
    public internal(set) var connection: HAConnection

    private var rejectedReconnectAttempts = 0
    private var rejectedReconnectWorkItem: DispatchWorkItem?
    private var connectivityObserver: NSObjectProtocol?
    /// When the websocket entered `.connecting`, so a connect that never completes can be told apart
    /// from one that is simply slow.
    private var webSocketConnectingSince: Date?

    /// How long the websocket may sit in `.connecting` before it is torn down and started over.
    ///
    /// HAKit times out pings, not connects: a socket whose connect never calls back stays
    /// `.connecting` for good, and asking it to `connect()` again is a no-op while that socket
    /// exists. Device logs show one left that way for eight hours. Long enough to cover a slow
    /// remote handshake plus HAKit's own backoff, and the periodic connect checks it every minute.
    static let stuckWebSocketConnectTimeout: TimeInterval = 90

    /// Carries a sensor update that failed to reach this server to a later attempt.
    private(set) lazy var sensorUpdateRetry = SensorUpdateRetry { [weak self] providers in
        guard let self else { return .value(()) }
        return Current.backgroundTask(withName: BackgroundTask.sensorUpdateRetry.rawValue) { _ in
            self.UpdateSensors(trigger: .Retry, limitedTo: providers)
        }
    }

    /// Backoff (seconds) for reconnect attempts after a rejected websocket; its count also bounds the
    /// number of attempts. Overridable for tests.
    static var rejectedReconnectDelays: [TimeInterval] = [0, 5, 10]

    public static var clientVersionDescription: String {
        "\(AppConstants.version) (\(AppConstants.build))"
    }

    public static var userAgent: String {
        // This matches Alamofire's generated string, for consistency with the past
        let bundle = AppConstants.BundleID
        let appVersion = AppConstants.version
        let appBuild = AppConstants.build

        let osNameVersion: String = {
            let version = ProcessInfo.processInfo.operatingSystemVersion
            let versionString = "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"

            let notCircularReferenceWrapper = DeviceWrapper()
            let osName = notCircularReferenceWrapper.systemName()
            return "\(osName) \(versionString)"
        }()

        return "Home Assistant/\(appVersion) (\(bundle); build:\(appBuild); \(osNameVersion))"
    }

    /// "Mobile/BUILD_NUMBER" is what CodeMirror sniffs for to decide iOS or not; other things likely look for Safari
    public static var applicationNameForUserAgent: String {
        HomeAssistantAPI.userAgent + " Mobile/HomeAssistant, like Safari"
    }

    /// Initialize an API object with an authenticated tokenManager.
    public init(server: Server, urlConfig: URLSessionConfiguration = .default) {
        self.server = server
        let tokenManager = TokenManager(server: server)
        self.tokenManager = tokenManager
        self.serverUnauthenticatedManager = HomeAssistantAPI.configureSessionManager(
            urlConfig: urlConfig,
            delegate: ClientCertificateSessionDelegate(server: server, presentsCertificateOnlyToServerHosts: true),
            trustManager: CustomServerTrustManager(server: server)
        )

        // Create URLSession for HAKit REST API calls with certificate handling
        Current.Log.info("[mTLS] Creating HAKit URLSession for server: \(server.info.name)")
        Current.Log.info("[mTLS] Has client certificate: \(server.info.connection.clientCertificate != nil)")
        Current.Log.info("[mTLS] Has security exceptions: \(server.info.connection.securityExceptions.hasExceptions)")

        let hakitURLSession = HomeAssistantAPI.makeCertificateAwareURLSession(server: server)

        let underlyingConnection = HAKit.connection(
            configuration: .init(
                connectionInfo: {
                    do {
                        // HAKit calls this closure synchronously whenever it (re)connects, so this
                        // is one of the few places that evaluates against cached network
                        // information. The cache is refreshed on connectivity changes and app
                        // lifecycle events, and HAKit re-invokes this closure on reconnect.
                        if let activeURL = server.info.connection.evaluateActiveURL() {
                            // Prepare client identity (SecIdentity) for mTLS if configured and the active URL is HTTPS
                            let clientIdentityProvider: HAConnectionInfo.ClientIdentityProvider?
                            if let clientCert = server.info.connection.clientCertificate,
                               activeURL.scheme?.lowercased() == "https" {
                                clientIdentityProvider = {
                                    try? ClientCertificateManager.shared.retrieveIdentity(for: clientCert)
                                }
                            } else {
                                clientIdentityProvider = nil
                            }

                            return try .init(
                                url: activeURL,
                                userAgent: HomeAssistantAPI.userAgent,
                                evaluateCertificate: { secTrust, completion in
                                    completion(
                                        Swift.Result<Void, Error> {
                                            try server.info.connection.securityExceptions.evaluate(secTrust)
                                        }
                                    )
                                },
                                clientIdentity: clientIdentityProvider
                            )
                        } else {
                            Current.clientEventStore.addEvent(.init(
                                text: "No active URL available to interact with API, please check if you have internal or external URL available, for internal URL you need to specify your network SSID otherwise for security reasons it won't be available.",
                                type: .networkRequest
                            ))
                            Current.Log.error("activeURL was not available when HAAPI called initializer")
                            return nil
                        }
                    } catch {
                        Current.Log.error("couldn't create connection info: \(error)")
                        return nil
                    }
                },
                fetchAuthToken: { completion in
                    tokenManager.bearerToken.done {
                        completion(.success($0.0))
                    }.catch { error in
                        let errorType = String(reflecting: type(of: error))
                        let errorDescription = String(describing: error)
                        Current.Log
                            .error("HAKit token fetch failed with error type: \(errorType), error: \(errorDescription)")
                        completion(.failure(Self.tokenFetchFailure(from: error)))
                    }
                }
            ),
            connectAutomatically: false,
            urlSession: hakitURLSession
        )
        self.connection = RetryAwareHAConnection(underlying: underlyingConnection)
        connection.delegate = self

        // Attached unconditionally (see makeCertificateAwareURLSession): the delegate resolves the
        // client certificate fresh at challenge time rather than gating on an init-time snapshot.
        let sessionDelegate: SessionDelegate = ClientCertificateSessionDelegate(server: server)

        let manager = HomeAssistantAPI.configureSessionManager(
            urlConfig: urlConfig,
            delegate: sessionDelegate,
            interceptor: newInterceptor(),
            trustManager: newServerTrustManager()
        )
        self.manager = manager

        removeOldDownloadDirectory()

        Current.sensors.register(observer: self)

        self.connectivityObserver = NotificationCenter.default.addObserver(
            forName: Current.connectivity.connectivityDidChangeNotification(),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.reconnectWebSocketIfStillConnecting()
        }
    }

    deinit {
        if let connectivityObserver {
            NotificationCenter.default.removeObserver(connectivityObserver)
        }
    }

    /// Builds a `URLSession` that presents this server's client certificate and honors its security
    /// exceptions (mTLS). Reused by HAKit's REST calls and, on watchOS, by direct REST execution.
    ///
    /// The provider is attached unconditionally and resolves the certificate fresh at challenge
    /// time. The certificate is not always present in the server-config snapshot when the session
    /// is built (e.g. the config was just restored from a source that did not carry it, or a
    /// Keychain read fell back to the sanitized GRDB mirror), yet is usable moments later. Gating
    /// session construction on that snapshot would leave the session permanently without the
    /// certificate, so every external, mTLS-protected request 403s for the process's lifetime.
    /// `onStep` narrates TLS challenge handling (client certificate / server trust) for callers with
    /// a live diagnostic trace — a challenge handler blocking on a Keychain read stalls the request
    /// before any timeout applies, and these lines are the only way to see that stage.
    ///
    /// On watchOS the session's delegate/completion callbacks are delivered on the main queue. The
    /// delegate queue is where URLSession schedules both the auth-challenge callbacks and the task
    /// completion handlers; a `nil` queue makes it use a private serial queue backed by the shared
    /// thread pool. That pool has been observed starved on watch hardware while a tap is handled and
    /// SwiftUI presents, so the private queue never runs — neither the TLS challenge, the task
    /// completion, nor even the request's own timeout is ever delivered and the request hangs
    /// silently. The main queue is the one proven to stay serviced there. iOS/macOS keep the default
    /// private queue (no reason to serialize this work onto the main thread there).
    public static func makeCertificateAwareURLSession(
        server: Server,
        configuration: URLSessionConfiguration = .ephemeral,
        onStep: ((String) -> Void)? = nil
    ) -> URLSession {
        let certificateProvider = HomeAssistantCertificateProvider(server: server, onStep: onStep)
        let delegate = HAURLSessionDelegate(certificateProvider: certificateProvider)
        #if os(watchOS)
        let delegateQueue: OperationQueue? = .main
        #else
        let delegateQueue: OperationQueue? = nil
        #endif
        return URLSession(configuration: configuration, delegate: delegate, delegateQueue: delegateQueue)
    }

    convenience init?() {
        if let server = Current.servers.all.first {
            self.init(server: server, urlConfig: .default)
        } else {
            return nil
        }
    }

    private static func configureSessionManager(
        urlConfig: URLSessionConfiguration = .default,
        delegate: SessionDelegate = SessionDelegate(),
        interceptor: Interceptor = .init(),
        trustManager: ServerTrustManager? = nil
    ) -> Session {
        let configuration = urlConfig

        var headers = configuration.httpAdditionalHeaders ?? [:]
        headers["User-Agent"] = Self.userAgent
        configuration.httpAdditionalHeaders = headers

        configuration.urlCache = nil
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData

        return Alamofire.Session(
            configuration: configuration,
            delegate: delegate,
            interceptor: interceptor,
            serverTrustManager: trustManager
        )
    }

    private func newInterceptor() -> Interceptor {
        .init(
            adapters: [
                ServerRequestAdapter(server: server),
            ], retriers: [
            ], interceptors: [
                tokenManager.authenticationInterceptor,
                RetryPolicy(),
            ]
        )
    }

    private func newServerTrustManager() -> ServerTrustManager {
        CustomServerTrustManager(server: server)
    }

    public func VideoStreamer() -> MJPEGStreamer {
        // Attached unconditionally, on every platform, for the same reason the REST session's
        // delegate is (see `makeCertificateAwareURLSession`): the delegate resolves the certificate
        // fresh at challenge time, so a streamer built before the server config carries the
        // certificate still presents it. Gating on the init-time snapshot left the watch's camera
        // notification stream permanently without a certificate, and an mTLS server refuses it.
        let delegate = MJPEGStreamerSessionDelegate(server: server)
        return MJPEGStreamer(manager: HomeAssistantAPI.configureSessionManager(
            delegate: delegate,
            interceptor: newInterceptor(),
            trustManager: newServerTrustManager()
        ))
    }

    public enum ConnectReason {
        case cold
        case warm
        case periodic
        case background

        var updateSensorTrigger: LocationUpdateTrigger {
            switch self {
            case .cold, .warm, .background:
                return .Launch
            case .periodic:
                return .Periodic
            }
        }
    }

    static func shouldAttemptAutomaticWebSocketConnect(for state: HAConnectionState) -> Bool {
        switch state {
        case .disconnected(reason: .disconnected), .connecting:
            return true
        case .disconnected(reason: .waitingToReconnect),
             .disconnected(reason: .rejected),
             .authenticating,
             .ready:
            return false
        }
    }

    /// Set while the app hands its setup to another app: nothing may open a websocket or refresh a
    /// registration until it is cleared.
    private static var connectionsSuspendedInProcess = false

    /// Set by the app during the hand-off; every process of the app also honours the hand-off phase
    /// persisted in the app group, so a widget or intent cannot reconnect once the setup has moved.
    public static var connectionsSuspended: Bool {
        get { connectionsSuspendedInProcess || AppMigrationHandoff.isActive }
        set { connectionsSuspendedInProcess = newValue }
    }

    public func connectWebSocketIfNeeded() {
        guard !Self.connectionsSuspended else {
            Current.Log.info("skipping automatic websocket connect while connections are suspended")
            return
        }
        let state = connection.state

        if case .connecting = state, let since = webSocketConnectingSince,
           Current.date().timeIntervalSince(since) >= Self.stuckWebSocketConnectTimeout {
            Current.Log.error(
                "websocket has been connecting for \(Int(Current.date().timeIntervalSince(since)))s; starting it over"
            )
            webSocketConnectingSince = nil
            // Only a disconnect drops the socket HAKit is waiting on; a bare connect() would keep it.
            connection.disconnect()
            connection.connect()
            return
        }

        guard Self.shouldAttemptAutomaticWebSocketConnect(for: state) else {
            Current.Log.info("skipping automatic websocket connect while state is \(state)")
            return
        }

        connection.connect()
    }

    func reconnectWebSocketIfStillConnecting() {
        guard case .connecting = connection.state else { return }
        Current.Log.info("network changed while websocket is connecting; re-evaluating its URL")
        connection.connect()
    }

    public func Connect(reason: ConnectReason) -> Promise<Void> {
        guard !Self.connectionsSuspended else {
            Current.Log.info("skipping connect for \(reason) while connections are suspended")
            return .value(())
        }
        Current.Log.info("running connect for \(reason)")

        // websocket
        connectWebSocketIfNeeded()

        return firstly { () -> Promise<Void> in
            guard !Current.isAppExtension else {
                Current.Log.info("skipping registration changes in extension")
                return Promise<Void>.value(())
            }
            guard !RegistrationOwnership().isRegisteredByAnotherDevice(server) else {
                Current.Log.info("leaving the registration with \(server.identifier) to the device it belongs to")
                return Promise<Void>.value(())
            }

            return updateRegistration().asVoid().recover { [self] error -> Promise<Void> in
                switch error as? WebhookError {
                case .unmappableValue,
                     .unexpectedType,
                     .unacceptableStatusCode(404),
                     .unacceptableStatusCode(410):
                    // cloudhook will send a 404 for deleted
                    // ha directly will send a 200 with an empty body for deleted

                    let message = "Integration is missing; registering."
                    Current.clientEventStore
                        .addEvent(ClientEvent(text: message, type: .networkRequest, payload: [
                            "error": String(describing: error),
                        ]))
                    return register()
                case .unregisteredIdentifier,
                     .unacceptableStatusCode,
                     .replaced,
                     .connectionsSuspended,
                     .none:
                    // not a WebhookError, or not one we think requires reintegration
                    Current.Log.info("not re-registering, but failed to update registration: \(error)")
                    throw error
                }
            }
        }.then { [self] () -> Promise<Void> in
            var promises: [Promise<Void>] = []

            if !Current.isAppExtension {
                promises.append(getConfig())
                promises.append(Current.modelManager.fetch(apis: [self]))
                promises.append(updateComplications(passively: false).asVoid())
                promises.append(registerSensorsIfAppVersionChanged())
            }

            promises.append(UpdateSensors(trigger: reason.updateSensorTrigger).asVoid())

            return when(fulfilled: promises).asVoid()
        }.get { _ in
            NotificationCenter.default.post(
                name: Self.didConnectNotification,
                object: nil,
                userInfo: nil
            )
        }
    }

    public func CreateEvent(eventType: String, eventData: [String: Any]) -> Promise<Void> {
        Current.webhooks.sendEphemeral(
            server: server,
            request: .init(type: "fire_event", data: [
                "event_type": eventType,
                "event_data": eventData,
            ])
        )
    }

    public func temporaryDownloadFileURL(appropriateFor downloadingURL: URL? = nil) -> URL? {
        let url = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
            // using a random file name so we always have one, see https://github.com/home-assistant/iOS/issues/1068
            .appendingPathComponent(UUID().uuidString, isDirectory: false)

        if let downloadingURL {
            return url.appendingPathExtension(downloadingURL.pathExtension)
        } else {
            return url
        }
    }

    private func removeOldDownloadDirectory() {
        let fileManager = FileManager.default

        if let downloadDataDir = fileManager.containerURL(
            forSecurityApplicationGroupIdentifier: AppConstants.AppGroupID
        )?.appendingPathComponent("downloadedData", isDirectory: true) {
            try? fileManager.removeItem(at: downloadDataDir)
        }
    }

    func downloadSession(for url: URL, needsAuth: Bool) -> Alamofire.Session {
        if needsAuth {
            return manager
        }

        guard let identity = url.hostAndPortIdentity,
              URL.hostAndPortIdentities(of: server.info.connection.configuredURLs).contains(identity) else {
            return Self.unauthenticatedManager
        }

        return serverUnauthenticatedManager
    }

    /// `base` with the path of `relative` appended and the query of `relative` kept as the query,
    /// e.g. `/media/local/snapshot.jpg?t=1` from a notification attachment. Appending the whole
    /// string as a path component would percent-encode the `?` into the path.
    private static func url(appendingPathAndQueryOf relative: URL, to base: URL) -> URL {
        let appended = base.appendingPathComponent(relative.path)
        guard let query = URLComponents(url: relative, resolvingAgainstBaseURL: false)?.percentEncodedQuery,
              var components = URLComponents(url: appended, resolvingAgainstBaseURL: false) else {
            return appended
        }
        components.percentEncodedQuery = query
        return components.url ?? appended
    }

    public func DownloadDataAt(url: URL, needsAuth: Bool) -> Promise<URL> {
        Promise { seal in
            Task { [self] in
                var finalURL = url

                let dataManager = downloadSession(for: url, needsAuth: needsAuth)

                if needsAuth {
                    guard let activeURL = await server.activeURL() else {
                        seal.reject(ServerConnectionError.noActiveURL(server.info.name))
                        return
                    }

                    if !url.absoluteString.hasPrefix(activeURL.absoluteString) {
                        Current.Log
                            .verbose("URL does not contain base URL, prepending base URL to \(url.absoluteString)")
                        finalURL = Self.url(appendingPathAndQueryOf: url, to: activeURL)
                    }

                    Current.Log.verbose("Data download needs auth!")
                }

                guard let downloadPath = temporaryDownloadFileURL(appropriateFor: finalURL) else {
                    Current.Log.error("Unable to get download path!")
                    seal.reject(APIError.cantBuildURL)
                    return
                }

                let destination: DownloadRequest.Destination = { _, _ in
                    (downloadPath, [.removePreviousFile, .createIntermediateDirectories])
                }

                dataManager.download(finalURL, to: destination).validate().responseData { downloadResponse in
                    switch downloadResponse.result {
                    case .success:
                        seal.fulfill(downloadResponse.fileURL!)
                    case let .failure(error):
                        seal.reject(error)
                    }
                }
            }
        }
    }

    /// - Parameter overrideURL: a base URL to reach the webhook through instead of the one the
    ///   connection would pick, for callers that already know which URL reaches the server.
    public func getConfig(overrideURL: URL? = nil) -> Promise<Void> {
        let promise: Promise<ConfigResponse> = Current.webhooks.sendEphemeral(
            server: server,
            request: .init(type: "get_config", data: [:]),
            overrideURL: overrideURL
        )

        return promise.done { [self] config in
            let previousVersion = server.info.version

            server.update { serverInfo in
                serverInfo.apply(config)
            }

            if LegacyWatchSensors.needsRetiring(reportedBy: config, on: server) {
                Task { [server] in await LegacyWatchSensors.retire(reportedBy: config, on: server) }
            }

            let fetchedVersion = server.info.version

            if fetchedVersion != previousVersion {
                Current.Log
                    .info("Server \(server.identifier) version changed from \(previousVersion) to \(fetchedVersion)")
                let changedServer = server
                DispatchQueue.main.async {
                    NotificationCenter.default.post(
                        name: Self.serverVersionDidChangeNotification,
                        object: changedServer
                    )
                }
            }

            Current.crashReporter.setUserProperty(value: config.Version, name: "HA_Version")
        }
    }

    public func CallService(
        domain: String,
        service: String,
        serviceData: [String: Any],
        triggerSource: AppTriggerSource,
        shouldLog: Bool = true
    ) -> Promise<Void> {
        Current.webhooks.send(
            identifier: .serviceCall,
            server: server,
            request: .init(type: "call_service", data: [
                "domain": domain,
                "service": service,
                "service_data": serviceData,
            ])
        )
    }

    /// Performs a `call_service` over the websocket and returns the action's response.
    ///
    /// Unlike `CallService` (which delivers via webhook and discards any response), this awaits the
    /// websocket result so actions that support a response (`SupportsResponse.OPTIONAL` / `.ONLY`)
    /// can surface their data. Set `returnResponse` only for actions that support a response.
    public func callServiceWithResponse(
        domain: String,
        service: String,
        serviceData: [String: Any],
        returnResponse: Bool
    ) -> Promise<CallServiceResponse> {
        connection.send(.callService(
            domain: domain,
            service: service,
            serviceData: serviceData,
            returnResponse: returnResponse
        )).promise
    }

    public func turnOnScript(scriptEntityId: String, triggerSource: AppTriggerSource) -> Promise<Void> {
        CallService(domain: Domain.script.rawValue, service: Service.turnOn.rawValue, serviceData: [
            "entity_id": scriptEntityId,
        ], triggerSource: triggerSource)
    }

    public func getCameraSnapshot(cameraEntityID: String) -> Promise<UIImage> {
        Promise { seal in
            Task { [self] in
                guard let queryUrl = await server.activeAPIURL()?
                    .appendingPathComponent("camera_proxy/\(cameraEntityID)") else {
                    seal.reject(ServerConnectionError.noActiveURL(server.info.name))
                    return
                }
                _ = manager.request(queryUrl)
                    .validate()
                    .responseData { response in
                        switch response.result {
                        case let .success(data):
                            if let image = UIImage(data: data) {
                                seal.fulfill(image)
                            } else {
                                seal.reject(APIError.invalidResponse)
                            }
                        case let .failure(error):
                            Current.Log.error("Error when attemping to GetCameraImage(): \(error)")
                            seal.reject(error)
                        }
                    }
            }
        }
    }

    public func endSession() -> Promise<Void> {
        connection.disconnect()
        return tokenManager.revokeToken().done { [tokenManager] _ in
            tokenManager.handleTokenRevoked()
        }
    }

    public func register(deviceName: String? = nil) -> Promise<Void> {
        let identity = Current.settingsStore.registrationIdentity(for: server)

        return request(
            path: "mobile_app/registrations",
            callingFunctionName: "\(#function)",
            method: .post,
            parameters: buildMobileAppRegistration(deviceID: identity.deviceID, deviceName: deviceName),
            encoding: JSONEncoding.default
        ).recover { error -> Promise<MobileAppRegistrationResponse> in
            if case AFError.responseValidationFailed(reason: .unacceptableStatusCode(code: 404)) = error {
                throw APIError.mobileAppComponentNotLoaded
            }

            throw error
        }.done { [server] (resp: MobileAppRegistrationResponse) in
            Current.Log.verbose("Registration response \(resp)")

            server.update { server in
                server.connection.set(address: resp.RemoteUIURL, for: .remoteUI)
                server.connection.cloudhookURL = resp.CloudhookURL
                server.connection.webhookID = resp.WebhookID
                server.connection.webhookSecret = resp.WebhookSecret
                if let deviceName, deviceName != server.mobileAppDeviceName {
                    server.setSetting(value: deviceName, for: .overrideDeviceName)
                }
                server.setSetting(value: server.mobileAppDeviceName, for: .registeredDeviceName)
                server.setSetting(value: identity.deviceID, for: .registeredDeviceID)
            }
            Current.settingsStore.updateRegistrationRecord(for: server.identifier) { record in
                record.current = identity
                if record.pending == identity {
                    record.pending = nil
                }
            }
        }
    }

    public func updateRegistration() -> Promise<MobileAppRegistrationResponse> {
        guard !RegistrationOwnership().isRegisteredByAnotherDevice(server) else {
            return Promise(error: RegistrationOwnershipError.registeredByAnotherDevice)
        }

        return Current.webhooks.sendEphemeral(
            server: server,
            request: .init(
                type: "update_registration",
                data: buildMobileAppUpdateRegistration()
            )
        ).get { [self] _ in
            rememberRegisteredDeviceName()
        }
    }

    /// Keeps the device name the registration carries on the server, for the watch to name itself after.
    private func rememberRegisteredDeviceName() {
        let name = server.info.mobileAppDeviceName
        guard server.info.setting(for: .registeredDeviceName) != name else { return }
        server.update { $0.setSetting(value: name, for: .registeredDeviceName) }
    }

    public func GetMobileAppConfig() -> Promise<MobileAppConfig> {
        firstly { () -> Promise<MobileAppConfig> in
            if server.info.version < .mobileAppConfig {
                let old: Promise<MobileAppConfigPush> = requestImmutable(
                    path: "ios/push",
                    callingFunctionName: "\(#function)"
                )
                return old.map { MobileAppConfig(push: $0) }
            } else {
                return requestImmutable(path: "ios/config", callingFunctionName: "\(#function)")
            }
        }.recover { error -> Promise<MobileAppConfig> in
            if case AFError.responseValidationFailed(reason: .unacceptableStatusCode(code: 404)) = error {
                Current.Log.info("ios component is not loaded; pretending there's no push config")
                return .value(.init())
            }

            throw error
        }
    }

    public func StreamCamera(entityId: String) -> Promise<StreamCameraResponse> {
        Current.webhooks.sendEphemeral(
            server: server,
            request: .init(
                type: "stream_camera",
                data: ["camera_entity_id": entityId]
            )
        )
    }

    private func buildMobileAppRegistration(deviceID: String, deviceName: String?) -> [String: Any] {
        let ident = with(mobileAppRegistrationRequestModel()) {
            $0.DeviceID = deviceID
            $0.DeviceName = deviceName ?? $0.DeviceName
        }
        var json = Mapper().toJSON(ident)

        if server.info.version < .canSendDeviceID {
            // device_id was added in 0.104, but prior it would error for unknown keys
            json.removeValue(forKey: "device_id")
        }

        return json
    }

    private func mobileAppRegistrationRequestModel() -> MobileAppRegistrationRequest {
        with(MobileAppRegistrationRequest()) {
            if let pushID = Current.settingsStore.pushID {
                var appData: [String: Any] = [
                    "push_url": AppConstants.Firebase.pushURLString,
                    "push_token": pushID,
                ]

                #if os(iOS) && !targetEnvironment(macCatalyst)
                if #available(iOS 17.2, *) {
                    // Push-to-start token (stored in Keychain at launch, updated via stream).
                    // The relay server uses this token to start a Live Activity entirely via APNs.
                    if let pushToStartToken = LiveActivityRegistry.storedPushToStartToken {
                        appData[LiveActivityRegistry.pushToStartRegistrationKey] = pushToStartToken
                    }
                }
                #endif

                $0.AppData = appData
            }

            $0.AppIdentifier = AppConstants.BundleID
            $0.AppName = Bundle.main.infoDictionary?["CFBundleDisplayName"] as? String
            $0.AppVersion = HomeAssistantAPI.clientVersionDescription
            $0.DeviceName = server.info.mobileAppDeviceName
            $0.Manufacturer = "Apple"
            $0.Model = Current.device.systemModel()
            $0.OSName = Current.device.systemName()
            $0.OSVersion = Current.device.systemVersion()
            $0.SupportsEncryption = true
        }
    }

    private func buildMobileAppUpdateRegistration() -> [String: Any] {
        let registerRequest = mobileAppRegistrationRequestModel()

        let ident = with(MobileAppUpdateRegistrationRequest()) {
            $0.AppData = registerRequest.AppData
            $0.AppVersion = registerRequest.AppVersion
            $0.DeviceName = registerRequest.DeviceName
            $0.Manufacturer = registerRequest.Manufacturer
            $0.Model = registerRequest.Model
            $0.OSVersion = registerRequest.OSVersion
        }

        return Mapper().toJSON(ident)
    }

    /// - Parameters:
    ///   - location: the fix to report, after any zone-event fuzzing.
    ///   - rawLocation: the fix as CoreLocation delivered it, when `location` was changed to agree with a
    ///     region event; `nil` means `location` is unchanged.
    public func SubmitLocation(
        updateType: LocationUpdateTrigger,
        location reportedLocation: CLLocation?,
        rawLocation: CLLocation? = nil,
        zone: AppZone?
    ) -> Promise<Void> {
        let supportsInZones = server.info.version >= .inZonesOnLocationUpdate
        let supportsRawLocation = server.info.version >= .rawLocationOnLocationUpdate
        let localMetadata = WebhookResponseLocation.localMetdata(
            trigger: updateType,
            zone: zone
        )

        return Guarantee<String?> { seal in
            Task {
                await seal(Current.connectivity.currentWiFiSSID())
            }
        }.then { [self] currentSSID -> Promise<Void> in
            let privacy = server.info.setting(for: .locationPrivacy)
            let update = WebhookUpdateLocation(
                privacy: privacy,
                trigger: updateType,
                location: reportedLocation,
                rawLocation: rawLocation,
                zone: zone,
                supportsInZones: supportsInZones,
                supportsRawLocation: supportsRawLocation,
                currentSSID: currentSSID,
                zonesContaining: { [server] in AppZone.zones(of: $0, in: server) }
            )
            let location = privacy == .exact ? reportedLocation : nil

            return firstly { () -> Promise<Void> in
                let accuracyAuthorization = Current.locationManager.accuracyAuthorization

                LocationHistoryEntry(
                    updateType: updateType,
                    location: location,
                    zone: zone,
                    accuracyAuthorization: accuracyAuthorization,
                    payload: update.toJSONString(prettyPrint: false) ?? "(unknown)"
                ).save()

                return .value(())
            }.map { () -> [String: Any] in
                let payloadDict = Mapper<WebhookUpdateLocation>().toJSON(update)
                Current.Log.info("Location update payload: \(payloadDict)")
                return payloadDict
            }.then { [self] payload in
                when(
                    resolved:
                    UpdateSensors(trigger: updateType, location: location).asVoid(),
                    Current.webhooks.send(
                        identifier: .location,
                        server: server,
                        request: .init(
                            type: "update_location",
                            data: payload,
                            localMetadata: localMetadata
                        )
                    )
                )
            }.asVoid()
        }
    }

    public var sharedEventDeviceInfo: [String: String] {
        [
            "sourceDevicePermanentID": AppConstants.PermanentID,
            "sourceDeviceName": server.info.mobileAppDeviceName,
            "sourceDeviceID": Current.settingsStore.deviceID,
        ]
    }

    public func legacyNotificationActionEvent(
        identifier: String,
        category: String?,
        actionData: Any?,
        textInput: String?
    ) -> (eventType: String, eventData: [String: Any]) {
        var eventData: [String: Any] = sharedEventDeviceInfo
        eventData["actionName"] = identifier

        if let category {
            eventData["categoryName"] = category
        }
        if let actionData {
            eventData["action_data"] = actionData
        }
        if let textInput {
            eventData["response_info"] = textInput
            eventData["textInput"] = textInput
        }

        return (eventType: "ios.notification_action_fired", eventData: eventData)
    }

    public func mobileAppNotificationActionEvent(
        identifier: String,
        category: String?,
        actionData: Any?,
        textInput: String?
    ) -> (eventType: String, eventData: [String: Any]) {
        var eventData = [String: Any]()
        eventData["action"] = identifier

        if let actionData {
            eventData["action_data"] = actionData
        }
        if let textInput {
            eventData["reply_text"] = textInput
        }

        return (eventType: "mobile_app_notification_action", eventData: eventData)
    }

    public func tagEvent(
        tagPath: String
    ) -> (eventType: String, eventData: [String: String]) {
        var eventData: [String: String] = sharedEventDeviceInfo
        eventData["tag_id"] = tagPath
        if server.info.version < .tagWebhookAvailable {
            eventData["device_id"] = Current.settingsStore.currentRegistrationIdentity(for: server).deviceID
        }
        return (eventType: "tag_scanned", eventData: eventData)
    }

    @available(watchOS, unavailable)
    public func zoneStateEvent(
        region: CLRegion,
        state: CLRegionState,
        zone: AppZone
    ) -> (eventType: String, eventData: [String: Any]) {
        var eventData: [String: Any] = sharedEventDeviceInfo
        eventData["zone"] = zone.entityId
        if region.identifier.contains("@"), let subId = region.identifier.split(separator: "@").last {
            eventData["multi_region_zone_id"] = String(subId)
        }
        if state == .inside {
            return (eventType: "ios.zone_entered", eventData: eventData)
        } else {
            return (eventType: "ios.zone_exited", eventData: eventData)
        }
    }

    public func shareEvent(
        entered: String,
        url: URL?,
        text: String?
    ) -> (eventType: String, eventData: [String: String]) {
        var eventData = sharedEventDeviceInfo
        eventData["entered"] = entered
        eventData["url"] = url?.absoluteString
        eventData["text"] = text

        return (
            eventType: "mobile_app.share",
            eventData: eventData
        )
    }

    public struct PushActionInfo: ImmutableMappable {
        public var identifier: String
        public var category: String?
        public var textInput: String?
        public var actionData: Any?

        public init?(response: UNNotificationResponse) {
            guard response.actionIdentifier != UNNotificationDefaultActionIdentifier else {
                return nil
            }

            self.identifier = UNNotificationContent.uncombinedAction(from: response.actionIdentifier)
            self.category = response.notification.request.content.categoryIdentifier
            self.actionData = response.notification.request.content.userInfo["homeassistant"]
            self.textInput = (response as? UNTextInputNotificationResponse)?.userText
        }

        /// Builds the same info for an action the app ran itself, without a `UNNotificationResponse`.
        /// The watch needs this: watchOS never hands a text-input response back to the app for a
        /// forwarded notification, so the watch collects the reply and fires the event on its own
        /// (see `DynamicNotificationViewModel.perform(textInputAction:)`).
        public init(content: UNNotificationContent, actionIdentifier: String, textInput: String?) {
            self.identifier = UNNotificationContent.uncombinedAction(from: actionIdentifier)
            self.category = content.categoryIdentifier
            self.actionData = content.userInfo["homeassistant"]
            self.textInput = textInput
        }

        public init(map: ObjectMapper.Map) throws {
            self.identifier = try map.value("identifier")
            self.category = try? map.value("category")
            self.textInput = try? map.value("textInput")
            self.actionData = try? map.value("actionData")
        }

        public func mapping(map: ObjectMapper.Map) {
            identifier >>> map["identifier"]
            category >>> map["category"]
            textInput >>> map["textInput"]
            actionData >>> map["actionData"]
        }
    }

    public func handlePushAction(for info: PushActionInfo) -> Promise<Void> {
        let actions = [
            legacyNotificationActionEvent(
                identifier: info.identifier,
                category: info.category,
                actionData: info.actionData,
                textInput: info.textInput
            ),
            mobileAppNotificationActionEvent(
                identifier: info.identifier,
                category: info.category,
                actionData: info.actionData,
                textInput: info.textInput
            ),
        ]

        return when(resolved: actions.map { action -> Promise<Void> in
            Current.Log.verbose("Sending action: \(action.eventType) payload: \(action.eventData)")
            return CreateEvent(eventType: action.eventType, eventData: action.eventData)
        }).map { results in
            for case let .rejected(error) in results {
                throw error
            }
        }
    }

    public func executeActionForDomainType(domain: Domain, entityId: String, state: String) -> Promise<Void> {
        var request: HATypedRequest<HAResponseVoid>?

        // Lock requires state-aware action
        if domain == .lock {
            guard let state = Domain.State(rawValue: state) else { return .value }
            switch state {
            case .unlocking, .unlocked, .opening:
                request = .lockLock(entityId: entityId)
            case .locked, .locking:
                request = .unlockLock(entityId: entityId)
            default:
                break
            }
        } else {
            // Use domain's main action for all other domains
            request = .executeMainAction(domain: domain, entityId: entityId, state: state)
        }

        if let request {
            return connection.send(request).promise
                .map { _ in () }
        } else {
            return .value
        }
    }

    /// - Parameter limitedToUniqueIDs: when given, only these sensors are registered. Used to push a
    ///   single enablement change without re-registering everything.
    public func registerSensors(limitedToUniqueIDs uniqueIDs: Set<String>? = nil) -> Promise<Void> {
        firstly {
            Current.sensors.sensors(reason: .registration, server: server).map(\.sensors)
        }.map { (sensors: [WebhookSensor]) -> [WebhookSensor] in
            guard let uniqueIDs else { return sensors }
            return sensors.filter { sensor in
                guard let uniqueID = sensor.UniqueID else { return false }
                return uniqueIDs.contains(uniqueID)
            }
        }.get { sensors in
            Current.Log.verbose("Registering sensors \(sensors.map(\.UniqueID))")
        }.thenMap { [server] sensor in
            Current.webhooks.send(
                server: server,
                request: .init(
                    type: "register_sensor",
                    data: sensor.registrationPayload(serverVersion: server.info.version)
                )
            )
        }.tap { result in
            Current.Log.info("finished registering sensors: \(result)")
        }.asVoid().get { [server] _ in
            guard uniqueIDs == nil else { return }
            SensorRegistrationVersionStore.recordRegistration(for: server.identifier)
        }
    }

    func registerSensorsIfAppVersionChanged() -> Promise<Void> {
        guard SensorRegistrationVersionStore.needsRegistration(for: server.identifier) else {
            return .value(())
        }

        Current.Log.info("registering all sensors with \(server.identifier) for this version of the app")

        return registerSensors().recover { error -> Promise<Void> in
            Current.Log.error("failed to register sensors for this version of the app: \(error)")
            return .value(())
        }
    }

    public func UpdateSensors(
        trigger: LocationUpdateTrigger,
        location: CLLocation? = nil
    ) -> Promise<Void> {
        UpdateSensors(trigger: trigger, limitedTo: nil, location: location)
    }

    func UpdateSensors(
        trigger: LocationUpdateTrigger,
        limitedTo: [SensorProvider.Type]?,
        location: CLLocation? = nil
    ) -> Promise<Void> {
        let retry = sensorUpdateRetry

        return firstly {
            Current.sensors.sensors(
                reason: .trigger(trigger.rawValue),
                limitedTo: limitedTo,
                location: location,
                server: server
            )
        }.map { sensorResponse -> (SensorResponse, [[String: Any]]) in
            Current.Log.info("updating sensors \(sensorResponse.sensors.map { $0.UniqueID ?? "unknown" })")
            let mapper = Mapper<WebhookSensor>(
                context: WebhookSensorContext(update: true),
                shouldIncludeNilValues: false
            )
            return (sensorResponse, mapper.toJSONArray(sensorResponse.sensors))
        }.then { [server] _, payload -> Promise<Void> in
            if payload.isEmpty {
                Current.Log.info("skipping network request for unchanged sensor update")
                return .value(())
            } else {
                // Numbered as the payload goes out rather than when the run started: an overlapping
                // run that started earlier but read later carries the newer values, and the webhook
                // manager replaces requests in this order too.
                let generation = retry.beginUpdate()
                return Current.webhooks.send(
                    identifier: .updateSensors,
                    server: server,
                    request: .init(type: "update_sensor_states", data: payload)
                ).tap { result in
                    switch result {
                    case .fulfilled:
                        retry.noteSuccess(generation: generation, limitedTo: limitedTo)
                    case let .rejected(error):
                        if error as? RegistrationOwnershipError == .registeredByAnotherDevice {
                            // Held back, not lost: this device reports once its registration is settled.
                            return
                        } else if error.isCancelled {
                            // Replaced by a newer request for this server; the retry decides.
                            Current.Log.info("sensor update for \(trigger) to \(server.info.name) was replaced")
                        } else {
                            Current.Log
                                .error("sensor update for \(trigger) failed to reach \(server.info.name): \(error)")
                        }
                        retry.noteFailure(generation: generation, limitedTo: limitedTo)
                    }
                }
            }
        }
    }

    #if os(iOS)
    public enum ManualUpdateType {
        case userRequested
        case appOpened
        case programmatic

        /// Only explicitly user-initiated updates may show the temporary full-accuracy prompt;
        /// app-open updates run on every foreground, where a recurring system prompt would be intrusive.
        var allowsTemporaryAccess: Bool {
            switch self {
            case .userRequested: return true
            case .appOpened, .programmatic: return false
            }
        }

        var locationUpdateTrigger: LocationUpdateTrigger {
            switch self {
            case .appOpened: return .Launch
            case .userRequested, .programmatic: return .Manual
            }
        }
    }

    public static func manuallyUpdate(
        applicationState: UIApplication.State,
        type: ManualUpdateType
    ) -> Promise<Void> {
        Current.backgroundTask(withName: BackgroundTask.manualLocationUpdate.rawValue) { _ in
            firstly { () -> Guarantee<Void> in
                Guarantee { seal in
                    // Reading `accuracyAuthorization` is a synchronous XPC round-trip to locationd,
                    // and on a cold launch it also waits for the daemon connection to come up. On
                    // the main thread — where `manuallyUpdate` is called from — that was half of
                    // the app's reported hangs, all of them inside this closure.
                    DispatchQueue.global(qos: .userInitiated).async {
                        guard Current.locationManager.accuracyAuthorization != .fullAccuracy,
                              type.allowsTemporaryAccess else {
                            // Already precise, or this trigger may not ask: nothing to request.
                            return seal(())
                        }

                        Current.Log.info("requesting full accuracy for manual update")
                        Current.locationManager.requestTemporaryFullAccuracyAuthorization(
                            purposeKey: "TemporaryFullAccuracyReasonManualUpdate"
                        ) { error in
                            Current.Log.info("got temporary full accuracy result: \(String(describing: error))")
                            seal(())
                        }
                    }
                }
            }.then { () -> Promise<Void> in
                let trigger = type.locationUpdateTrigger

                func updateWithoutLocation() -> Promise<Void> {
                    when(fulfilled: Current.apis.map { $0.UpdateSensors(trigger: trigger) })
                }

                if Current.settingsStore.isLocationEnabled(for: applicationState) {
                    return firstly {
                        Current.location.oneShotLocation(trigger, nil)
                    }.then { location in
                        when(fulfilled: Current.apis.map { api in
                            api.SubmitLocation(updateType: trigger, location: location, zone: nil)
                        }).asVoid()
                    }.recover { error -> Promise<Void> in
                        if error is CLError || error is OneShotError {
                            Current.Log.info("couldn't get location, sending remaining sensor data")
                            return updateWithoutLocation()
                        } else {
                            throw error
                        }
                    }
                } else {
                    return updateWithoutLocation()
                }
            }
        }
    }
    #endif

    private final class ProfilePictureCancellable: HACancellable {
        private(set) var isCancelled = false
        private var cancellables = [HACancellable]()
        private var downloadRequest: Request?

        func add(_ cancellable: HACancellable) {
            if isCancelled {
                cancellable.cancel()
            } else {
                cancellables.append(cancellable)
            }
        }

        func setDownloadRequest(_ request: Request) {
            if isCancelled {
                request.cancel()
            } else {
                downloadRequest = request
            }
        }

        func cancel() {
            guard !isCancelled else { return }

            isCancelled = true
            cancellables.forEach { $0.cancel() }
            downloadRequest?.cancel()
            cancellables.removeAll()
            downloadRequest = nil
        }
    }

    var profileNameCacheKey: String {
        "profile-name-\(server.identifier.rawValue)"
    }

    public func cachedProfileName(completion: @escaping (String?) -> Void) {
        Current.diskCache.value(for: profileNameCacheKey)
            .done { (name: String) in
                completion(name)
            }
            .catch { _ in
                completion(nil)
            }
    }

    private func updateProfileNameCache(_ name: String?) {
        guard let name, !name.isEmpty else {
            Current.diskCache.delete(for: profileNameCacheKey).catch { error in
                Current.Log.error("Failed to remove cached profile name: \(error)")
            }
            return
        }
        Current.diskCache.set(name, for: profileNameCacheKey).catch { error in
            Current.Log.error("Failed to cache profile name: \(error)")
        }
    }

    @discardableResult
    public func currentUser(completion: @escaping (HAResponseCurrentUser?) -> Void) -> HACancellable {
        connection.send(HATypedRequest<HAResponseCurrentUser>.fetchCurrentUser()) { [weak self] result in
            switch result {
            case let .success(user):
                self?.updateProfileNameCache(user.name)
                completion(user)
            case let .failure(error):
                Current.Log.error("Failed to retrieve current user: \(error)")
                completion(nil)
            }
        }
    }

    private enum ProfilePictureURLResult {
        /// A picture is configured and its URL resolved successfully.
        case url(URL)
        /// The server responded and the user has no picture configured.
        case missing
        /// The picture's existence could not be determined (e.g. no connectivity).
        case failure
    }

    @discardableResult
    public func profilePictureURL(
        for user: HAResponseCurrentUser,
        completion: @escaping (URL?) -> Void
    ) -> HACancellable {
        resolveProfilePictureURL(for: user) { result in
            if case let .url(url) = result {
                completion(url)
            } else {
                completion(nil)
            }
        }
    }

    private func resolveProfilePictureURL(
        for user: HAResponseCurrentUser,
        completion: @escaping (ProfilePictureURLResult) -> Void
    ) -> HACancellable {
        connection.send(HATypedRequest<[HAEntity]>.fetchStates()) { [weak self] result in
            switch result {
            case let .success(states):
                guard let person = states.first(where: { $0.attributes["user_id"] as? String == user.id }) else {
                    // Not conclusive that no picture is configured, so not `.missing`.
                    Current.Log.error("Profile picture: No person found for user \(user.id)")
                    completion(.failure)
                    return
                }

                guard let path = person.attributes["entity_picture"] as? String else {
                    Current.Log.error("Profile picture: Missing URL for user entity picture, user id \(user.id)")
                    completion(.missing)
                    return
                }

                // @MainActor so the completion fires on the main queue like every other branch
                // (HAKit's callback queue), which UI callers rely on.
                Task { @MainActor in
                    guard let url = await self?.resolvedProfilePictureURL(from: path) else {
                        Current.Log.error("Profile picture: Invalid URL for user entity picture, user id \(user.id)")
                        completion(.failure)
                        return
                    }

                    completion(.url(url))
                }
            case let .failure(error):
                Current.Log.error("Failed to retrieve states for profile picture: \(error)")
                completion(.failure)
            }
        }
    }

    @discardableResult
    public func profilePictureURL(completion: @escaping (URL?) -> Void) -> HACancellable {
        let cancellable = ProfilePictureCancellable()

        cancellable.add(currentUser { [weak self] user in
            guard !cancellable.isCancelled else { return }
            guard let self, let user else {
                completion(nil)
                return
            }

            cancellable.add(profilePictureURL(for: user) { url in
                guard !cancellable.isCancelled else { return }
                completion(url)
            })
        })

        return cancellable
    }

    /// The completion may be called twice: first with a previously cached picture (if one exists),
    /// then with the freshly fetched picture. When the fetch fails and a cached picture was already
    /// delivered, the cached delivery stands and no `nil` follows.
    @discardableResult
    public func profilePicture(
        for user: HAResponseCurrentUser,
        completion: @escaping (UIImage?) -> Void
    ) -> HACancellable {
        updateProfileNameCache(user.name)
        let cancellable = ProfilePictureCancellable()

        cachedProfilePicture { [weak self] cached in
            guard !cancellable.isCancelled else { return }

            if let cached {
                completion(cached)
            }

            guard let self else {
                if cached == nil { completion(nil) }
                return
            }

            fetchRemoteProfilePicture(
                for: user,
                cancellable: cancellable,
                hasCachedFallback: cached != nil,
                completion: completion
            )
        }

        return cancellable
    }

    /// The completion may be called twice: first with a previously cached picture (if one exists),
    /// then with the freshly fetched picture. When the fetch fails and a cached picture was already
    /// delivered, the cached delivery stands and no `nil` follows.
    @discardableResult
    public func profilePicture(completion: @escaping (UIImage?) -> Void) -> HACancellable {
        let cancellable = ProfilePictureCancellable()

        cachedProfilePicture { [weak self] cached in
            guard !cancellable.isCancelled else { return }

            if let cached {
                completion(cached)
            }

            let hasCachedFallback = cached != nil

            guard let self else {
                if !hasCachedFallback { completion(nil) }
                return
            }

            cancellable.add(currentUser { [weak self] user in
                guard !cancellable.isCancelled else { return }
                guard let self, let user else {
                    if !hasCachedFallback { completion(nil) }
                    return
                }

                fetchRemoteProfilePicture(
                    for: user,
                    cancellable: cancellable,
                    hasCachedFallback: hasCachedFallback,
                    completion: completion
                )
            })
        }

        return cancellable
    }

    private func fetchRemoteProfilePicture(
        for user: HAResponseCurrentUser,
        cancellable: ProfilePictureCancellable,
        hasCachedFallback: Bool,
        completion: @escaping (UIImage?) -> Void
    ) {
        cancellable.add(resolveProfilePictureURL(for: user) { [weak self] result in
            guard !cancellable.isCancelled else { return }
            guard let self else {
                if !hasCachedFallback { completion(nil) }
                return
            }

            switch result {
            case let .url(url):
                let request = manager.download(url).validate()
                cancellable.setDownloadRequest(request)
                request.responseData { response in
                    guard !cancellable.isCancelled else { return }
                    switch response.result {
                    case let .success(data):
                        if let image = UIImage(data: data) {
                            self.storeProfilePictureInCache(data)
                            completion(image)
                        } else if !hasCachedFallback {
                            completion(nil)
                        }
                    case let .failure(error):
                        Current.Log.error("Failed to download profile picture: \(error)")
                        if !hasCachedFallback {
                            completion(nil)
                        }
                    }
                }
            case .missing:
                // The server affirmatively has no picture; a stale cached one must not resurface.
                removeProfilePictureFromCache()
                completion(nil)
            case .failure:
                if !hasCachedFallback { completion(nil) }
            }
        })
    }

    var profilePictureCacheKey: String {
        "profile-picture-\(server.identifier.rawValue)"
    }

    /// Completes with the last successfully fetched profile picture, without any network access.
    /// Useful to show something immediately, or when the server is unreachable.
    public func cachedProfilePicture(completion: @escaping (UIImage?) -> Void) {
        Current.diskCache.value(for: profilePictureCacheKey)
            .done { (data: Data) in
                completion(UIImage(data: data))
            }
            .catch { _ in
                completion(nil)
            }
    }

    private func storeProfilePictureInCache(_ data: Data) {
        Current.diskCache.set(data, for: profilePictureCacheKey).catch { error in
            Current.Log.error("Failed to cache profile picture: \(error)")
        }
    }

    private func removeProfilePictureFromCache() {
        Current.diskCache.delete(for: profilePictureCacheKey).catch { error in
            Current.Log.error("Failed to remove cached profile picture: \(error)")
        }
    }

    private func resolvedProfilePictureURL(from path: String) async -> URL? {
        guard let activeURL = await server.activeURL() else {
            return nil
        }

        guard let url = URL(string: path, relativeTo: activeURL)?.absoluteURL else {
            return nil
        }

        guard url.hasSameOrigin(as: activeURL) else {
            return nil
        }

        return url
    }
}

private extension URL {
    func hasSameOrigin(as other: URL) -> Bool {
        guard let scheme = scheme?.lowercased(),
              let otherScheme = other.scheme?.lowercased(),
              let host = host?.lowercased(),
              let otherHost = other.host?.lowercased() else {
            return false
        }

        return scheme == otherScheme &&
            host == otherHost &&
            normalizedOriginPort == other.normalizedOriginPort
    }

    private var normalizedOriginPort: Int? {
        if let port {
            return port
        }

        switch scheme?.lowercased() {
        case "http":
            return 80
        case "https":
            return 443
        default:
            return nil
        }
    }
}

/// Certificate provider implementation for Home Assistant servers
private class HomeAssistantCertificateProvider: HACertificateProvider {
    private let server: Server
    /// Optional live narration of challenge handling; announced BEFORE the potentially blocking
    /// work (Keychain read, trust evaluation) so a hang names the step it never returned from.
    private let onStep: ((String) -> Void)?

    init(server: Server, onStep: ((String) -> Void)? = nil) {
        self.server = server
        self.onStep = onStep
    }

    func provideClientCertificate(
        for challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        Current.Log.info("[mTLS HAKit] Client certificate requested")

        guard let clientCertificate = server.info.connection.clientCertificate else {
            Current.Log.warning("[mTLS HAKit] Client certificate requested but none configured")
            completionHandler(.performDefaultHandling, nil)
            return
        }

        onStep?("TLS: client certificate requested — reading it from the Keychain…")
        do {
            let credential = try ClientCertificateManager.shared.urlCredential(for: clientCertificate)
            Current.Log.info("[mTLS HAKit] Using client certificate: \(clientCertificate.displayName)")
            onStep?("TLS: using client certificate \(clientCertificate.displayName)")
            completionHandler(.useCredential, credential)
        } catch {
            Current.Log.error("[mTLS HAKit] Failed to get credential: \(error)")
            onStep?("TLS: client certificate unavailable (\(error.localizedDescription))")
            completionHandler(.cancelAuthenticationChallenge, nil)
        }
    }

    func evaluateServerTrust(
        _ serverTrust: SecTrust,
        forHost host: String,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        Current.Log.info("[mTLS HAKit] Evaluating server trust for: \(host)")

        onStep?("TLS: evaluating server trust for \(host)…")
        do {
            try server.info.connection.securityExceptions.evaluate(serverTrust)
            Current.Log.info("[mTLS HAKit] Server trust validation successful")
            onStep?("TLS: server trust accepted")
            let credential = URLCredential(trust: serverTrust)
            completionHandler(.useCredential, credential)
        } catch {
            Current.Log.error("[mTLS HAKit] Server trust validation failed: \(error)")
            onStep?("TLS: server trust rejected (\(error.localizedDescription))")
            completionHandler(.rejectProtectionSpace, nil)
        }
    }
}

/// Prevents pending websocket work from resetting HAKit's reconnect backoff.
final class RetryAwareHAConnection: HAConnection {
    private let underlying: HAConnection

    weak var delegate: HAConnectionDelegate?

    var configuration: HAConnectionConfiguration {
        get { underlying.configuration }
        set { underlying.configuration = newValue }
    }

    var state: HAConnectionState {
        underlying.state
    }

    var caches: HACachesContainer {
        underlying.caches
    }

    var callbackQueue: DispatchQueue {
        get { underlying.callbackQueue }
        set { underlying.callbackQueue = newValue }
    }

    init(underlying: HAConnection) {
        self.underlying = underlying
        underlying.delegate = self
    }

    func connect() {
        underlying.connect()
    }

    func disconnect() {
        underlying.disconnect()
    }

    @discardableResult
    func send(
        _ request: HARequest,
        completion: @escaping RequestCompletion
    ) -> HACancellable {
        connectIfNeeded(for: request)
        return underlying.send(request, completion: completion)
    }

    @discardableResult
    func send<T>(
        _ request: HATypedRequest<T>,
        completion: @escaping (Swift.Result<T, HAError>) -> Void
    ) -> HACancellable {
        connectIfNeeded(for: request.request)
        return underlying.send(request, completion: completion)
    }

    @discardableResult
    func subscribe(
        to request: HARequest,
        handler: @escaping SubscriptionHandler
    ) -> HACancellable {
        connectIfNeeded(for: request)
        return underlying.subscribe(to: request, handler: handler)
    }

    @discardableResult
    func subscribe(
        to request: HARequest,
        initiated: @escaping SubscriptionInitiatedHandler,
        handler: @escaping SubscriptionHandler
    ) -> HACancellable {
        connectIfNeeded(for: request)
        return underlying.subscribe(to: request, initiated: initiated, handler: handler)
    }

    @discardableResult
    func subscribe<T>(
        to request: HATypedSubscription<T>,
        handler: @escaping (HACancellable, T) -> Void
    ) -> HACancellable {
        connectIfNeeded(for: request.request)
        return underlying.subscribe(to: request, handler: handler)
    }

    @discardableResult
    func subscribe<T>(
        to request: HATypedSubscription<T>,
        initiated: @escaping SubscriptionInitiatedHandler,
        handler: @escaping (HACancellable, T) -> Void
    ) -> HACancellable {
        connectIfNeeded(for: request.request)
        return underlying.subscribe(to: request, initiated: initiated, handler: handler)
    }

    private func connectIfNeeded(for request: HARequest) {
        switch request.type {
        case .rest:
            return
        case .webSocket, .sttData:
            break
        }

        guard !HomeAssistantAPI.connectionsSuspended,
              HomeAssistantAPI.shouldAttemptAutomaticWebSocketConnect(for: underlying.state) else {
            return
        }

        underlying.connect()
    }
}

extension RetryAwareHAConnection: HAConnectionDelegate {
    func connection(_ connection: HAConnection, didTransitionTo state: HAConnectionState) {
        delegate?.connection(self, didTransitionTo: state)
        NotificationCenter.default.post(
            name: HAConnectionState.didTransitionToStateNotification,
            object: self
        )
    }
}

extension HomeAssistantAPI.APIError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .managerNotAvailable:
            return L10n.HaApi.ApiError.managerNotAvailable
        case .invalidResponse:
            return L10n.HaApi.ApiError.invalidResponse
        case .cantBuildURL:
            return L10n.HaApi.ApiError.cantBuildUrl
        case .notConfigured:
            return L10n.HaApi.ApiError.notConfigured
        case .updateNotPossible:
            return L10n.HaApi.ApiError.updateNotPossible
        case .mobileAppComponentNotLoaded:
            return L10n.HaApi.ApiError.mobileAppComponentNotLoaded
        case let .mustUpgradeHomeAssistant(current: current, minimum: minimum):
            return L10n.HaApi.ApiError.mustUpgradeHomeAssistant(
                current.description,
                minimum.description
            )
        case .noAPIAvailable:
            return L10n.HaApi.ApiError.noAvailableApi
        case .unknown:
            return L10n.HaApi.ApiError.unknown
        }
    }
}

extension HomeAssistantAPI: SensorObserver {
    public func sensorContainer(
        _ container: SensorContainer,
        didSignalForUpdateBecause reason: SensorContainerUpdateReason,
        lastUpdate: SensorObserverUpdate?
    ) {
        Current.backgroundTask(withName: BackgroundTask.signaledUpdateSensors.rawValue) { _ in
            firstly { () -> Promise<Void> in
                guard case let .settingsChange(changedUniqueIDs, serverIDs) = reason,
                      !changedUniqueIDs.isEmpty,
                      // An empty list is a change that isn't about one server, so every one of them
                      // re-registers; otherwise only the servers whose selection actually moved do.
                      serverIDs.isEmpty || serverIDs.contains(server.identifier) else {
                    return .value(())
                }
                // Carries the new enablement to Home Assistant, which only `register_sensor` can do.
                return registerSensors(limitedToUniqueIDs: Set(changedUniqueIDs))
            }.recover { error -> Promise<Void> in
                // A failed registration must not stop the state update that follows it.
                Current.Log.error("failed to register sensors after enablement change: \(error)")
                return .value(())
            }.then {
                self.UpdateSensors(trigger: .Signaled)
            }
        }.cauterize()
    }

    public func sensorContainer(_ container: SensorContainer, didUpdate update: SensorObserverUpdate) {
        // we don't do anything for this
    }
}

extension HomeAssistantAPI: HAConnectionDelegate {
    public func connection(_ connection: HAConnection, didTransitionTo state: HAConnectionState) {
        if case .connecting = state {
            if webSocketConnectingSince == nil {
                webSocketConnectingSince = Current.date()
            }
        } else {
            webSocketConnectingSince = nil
        }

        switch state {
        case .ready:
            resetRejectedReconnectRecovery()
        case .disconnected(reason: .rejected):
            invalidateRejectedAccessToken()
            scheduleRejectedReconnectRecoveryIfNeeded()
        case let .disconnected(reason: .waitingToReconnect(lastError: error, atLatest: _, retryCount: _)):
            guard let tokenFetchFailure = error as? TokenFetchFailure,
                  tokenFetchFailure.shouldDisconnectPermanently else {
                return
            }
            Current.Log.info("stopping websocket reconnects after fatal auth token fetch failure")
            connection.disconnect()
        case .connecting, .authenticating, .disconnected(reason: .disconnected):
            break
        }
    }

    /// A rejected websocket means the server refused the access token we just authenticated with, even
    /// though its client-side expiration still said it was valid — typically because the server was
    /// rebuilt or the refresh token was revoked. The stored token is the one the socket authenticated
    /// with (HAKit fetches it for every connect), so marking it rejected sends the next reconnect
    /// through a real token refresh instead of re-sending the same rejected token until we give up.
    /// The refresh either mints a working token or fails with 400...403, which is what surfaces the
    /// re-authentication screen.
    private func invalidateRejectedAccessToken() {
        tokenManager.handleAccessTokenRejected(server.info.token.accessToken)
    }

    /// Recovers from a rejected websocket (`auth: invalid`): HAKit won't auto-reconnect a rejected
    /// connection, so we explicitly `connect()` (re-resolving the URL and refreshing the token), bounded by
    /// a backoff budget so a genuinely-invalid token can't loop on Home Assistant's auth-ban endpoint.
    private func scheduleRejectedReconnectRecoveryIfNeeded() {
        guard rejectedReconnectAttempts < Self.rejectedReconnectDelays.count else {
            Current.Log.error("websocket rejected; giving up after \(rejectedReconnectAttempts) attempts")
            // Drop any still-pending final attempt so we don't fire another `connect()` after giving up.
            rejectedReconnectWorkItem?.cancel()
            rejectedReconnectWorkItem = nil
            return
        }

        let delay = Self.rejectedReconnectDelays[rejectedReconnectAttempts]
        rejectedReconnectAttempts += 1
        let attempt = rejectedReconnectAttempts

        Current.Log.info("websocket rejected; scheduling reconnect attempt \(attempt) in \(delay)s")

        rejectedReconnectWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            guard case .disconnected(reason: .rejected) = connection.state else { return }
            Current.Log.info("retrying websocket connect after rejection (attempt \(attempt))")
            connection.connect()
        }
        rejectedReconnectWorkItem = workItem
        // Schedule on the connection's callback queue so reading `connection.state` and calling `connect()`
        // stay serialized with HAKit's own delegate callbacks instead of racing across queues.
        connection.callbackQueue.asyncAfter(deadline: .now() + delay, execute: workItem)
    }

    private func resetRejectedReconnectRecovery() {
        rejectedReconnectWorkItem?.cancel()
        rejectedReconnectWorkItem = nil
        rejectedReconnectAttempts = 0
    }
}
