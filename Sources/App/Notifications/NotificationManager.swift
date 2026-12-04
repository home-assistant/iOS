import CallbackURLKit
import FirebaseMessaging
import Foundation
import MediaPlayer
import PromiseKit
import Shared
import SwiftUI
import UserNotifications
import XCGLogger

#if DEBUG
private let forceDisableLocalPushForLiveActivityTesting = false
#endif

class NotificationManager: NSObject, LocalPushManagerDelegate {
    lazy var localPushManager: NotificationManagerLocalPushInterface = {
        #if DEBUG
        if forceDisableLocalPushForLiveActivityTesting {
            return NotificationManagerLocalPushInterfaceDisallowed()
        }
        #endif

        #if targetEnvironment(simulator)
        return NotificationManagerLocalPushInterfaceDirect(delegate: self)
        #else
        if Current.isCatalyst {
            return NotificationManagerLocalPushInterfaceDirect(delegate: self)
        } else {
            return NotificationManagerLocalPushInterfaceExtension()
        }
        #endif
    }()

    var commandManager = NotificationCommandManager()

    /// Rings `incoming_call` notifications through CallKit. Created on first use: until the user switches
    /// incoming calls on, nothing touches CallKit.
    lazy var incomingCallController = IncomingCallController()

    /// Offers a notification's own actions when a plain tap on it has nothing else to do.
    let tapActionPresenter = NotificationTapActionPresenter()

    /// Hidden, off-screen volume view; `MPVolumeView` only drives the hardware volume while in a window.
    private lazy var volumeControlView = MPVolumeView(frame: CGRect(x: -2000, y: -2000, width: 1, height: 1))

    override init() {
        super.init()
        // Reached for local push delivered to the app itself (simulator); on devices the PushProvider extension
        // receives local push and hands calls over through `NEAppPushDelegate`.
        commandManager.register(
            command: IncomingCallRequest.command,
            handler: IncomingCallCommandHandler { [weak self] request, _ in
                DispatchQueue.main.async { self?.incomingCallController.report(request) }
            }
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(didBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }

    func setupNotifications() {
        UNUserNotificationCenter.current().delegate = self
        IncomingCallFeature.enforceAvailability()
        if let extensionInterface = localPushManager as? NotificationManagerLocalPushInterfaceExtension {
            extensionInterface.incomingCallHandler = { [weak self] userInfo in
                self?.reportIncomingCallFromExtension(userInfo: userInfo)
            }
        }
        if Manager.shared.callbackURLScheme == nil {
            Manager.shared.callbackURLScheme = Manager.urlSchemes?.first
        }
    }

    @objc private func didBecomeActive() {
        if Current.settingsStore.clearBadgeAutomatically {
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
        localPushManager.scheduleAppOpenLocalPushRetries()
        #if os(iOS) && !targetEnvironment(macCatalyst)
        if #available(iOS 17.2, *) {
            // Catch ends and starts enqueued by the extension while the app was suspended.
            LiveActivityPendingEndObserver.drain()
            LiveActivityPendingStartObserver.drain()
        }
        #endif
    }

    /// The PushProvider extension launched the app with `NEAppPushProvider.reportIncomingCall(userInfo:)`, after
    /// it routed the call to CallKit. iOS requires a call to be reported for such a launch, so one always is:
    /// the payload is checked again here, and a payload that does not hold up is reported and ended at once.
    private func reportIncomingCallFromExtension(userInfo: [AnyHashable: Any]) {
        let hadict = userInfo as? [String: Any] ?? [:]
        let server = (hadict["webhook_id"] as? String).flatMap { Current.servers.server(forWebhookID: $0) }

        guard let server, case let .success(request) = IncomingCallRequest.parse(
            homeassistant: hadict,
            serverURLs: IncomingCallRouting.serverURLs(for: server)
        ) else {
            Current.Log.error("incoming call from the push extension did not validate, ending it")
            incomingCallController.reportInvalidCall()
            return
        }

        guard IncomingCallFeature.isEnabled else {
            // The extension still had the switch on (for instance right after moving from TestFlight to the App
            // Store build). It already suppressed the notification, so show it now.
            Current.Log.info("incoming calls are off, showing \(request.tag) as a notification")
            incomingCallController.reportInvalidCall()
            IncomingCallController.defaultPostFallback(request)
            return
        }

        incomingCallController.report(request, mustReport: true)
    }

    private func openCamera(from userInfo: [AnyHashable: Any]?) {
        guard let entityId = cameraEntityId(from: userInfo) else {
            Current.Log.error("Received kiosk_show_camera command without a valid camera entity_id")
            return
        }

        Current.sceneManager.webViewControllerPromise
            .done(on: .main) { [weak self] webViewController in
                guard let self else { return }
                let server = cameraServer(from: userInfo, fallback: webViewController.server)
                CameraOverlayPresenter.shared.show(entityId: entityId, server: server, on: webViewController)
            }.catch { error in
                Current.Log.error("Failed to show camera from push command: \(error)")
            }
    }

    private func cameraEntityId(from userInfo: [AnyHashable: Any]?) -> String? {
        guard let userInfo else { return nil }

        if let entityId = userInfo["entity_id"] as? String, entityId.hasPrefix("camera.") {
            return entityId
        }

        if let homeassistant = userInfo["homeassistant"] as? [String: Any],
           let entityId = homeassistant["entity_id"] as? String,
           entityId.hasPrefix("camera.") {
            return entityId
        }

        if let homeassistant = userInfo["homeassistant"] as? [AnyHashable: Any],
           let entityId = homeassistant["entity_id"] as? String,
           entityId.hasPrefix("camera.") {
            return entityId
        }

        return nil
    }

    private func webhookId(from userInfo: [AnyHashable: Any]?) -> String? {
        guard let userInfo else { return nil }

        if let webhookId = userInfo["webhook_id"] as? String {
            return webhookId
        }

        if let homeassistant = userInfo["homeassistant"] as? [String: Any] {
            return homeassistant["webhook_id"] as? String
        }

        if let homeassistant = userInfo["homeassistant"] as? [AnyHashable: Any] {
            return homeassistant["webhook_id"] as? String
        }

        return nil
    }

    private func cameraServer(from userInfo: [AnyHashable: Any]?, fallback: Server) -> Server {
        guard let webhookId = webhookId(from: userInfo),
              let server = Current.servers.server(forWebhookID: webhookId) else {
            return fallback
        }

        return server
    }

    private func hideCamera() {
        Current.sceneManager.webViewControllerPromise
            .done(on: .main) { webViewController in
                CameraOverlayPresenter.shared.hide(on: webViewController)
            }.catch { error in
                Current.Log.error("Failed to hide camera from push command: \(error)")
            }
    }

    private func setScreenBrightness(_ level: Float) {
        let clamped = CGFloat(min(max(level, 0), 1))
        DispatchQueue.main.async {
            Current.setScreenBrightness(clamped)
            Current.Log.info("Kiosk set screen brightness to \(clamped)")
        }
    }

    private func setSystemVolume(_ level: Float) {
        let clamped = min(max(level, 0), 1)
        Current.sceneManager.webViewControllerPromise
            .done(on: .main) { [weak self] webViewController in
                guard let self else { return }
                if volumeControlView.superview == nil {
                    webViewController.view.addSubview(volumeControlView)
                }
                // The slider only exists once the view is in the hierarchy, so read it on the next loop.
                DispatchQueue.main.async {
                    guard let slider = self.volumeControlView.subviews.compactMap({ $0 as? UISlider }).first else {
                        Current.Log.error("Unable to locate system volume slider for kiosk command")
                        return
                    }
                    slider.setValue(clamped, animated: false)
                    slider.sendActions(for: .touchUpInside)
                    Current.Log.info("Kiosk set system volume to \(clamped)")
                }
            }.catch { error in
                Current.Log.error("Failed to set volume from push command: \(error)")
            }
    }

    func resetPushID() -> Promise<String> {
        firstly {
            Promise<Void> { seal in
                Messaging.messaging().deleteToken(completion: seal.resolve)
            }
        }.then {
            Promise<String> { seal in
                Messaging.messaging().token(completion: seal.resolve)
            }
        }
    }

    func setupFirebase() {
        Current.Log.verbose("Calling UIApplication.shared.registerForRemoteNotifications()")
        UIApplication.shared.registerForRemoteNotifications()

        Messaging.messaging().delegate = self
        Messaging.messaging().isAutoInitEnabled = Current.settingsStore.privacy.messaging
    }

    func didFailToRegisterForRemoteNotifications(error: Error) {
        Current.Log.error("failed to register for remote notifications: \(error)")
    }

    func didRegisterForRemoteNotifications(deviceToken: Data) {
        let apnsToken = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        Current.Log.verbose(
            "Successfully registered for push notifications! APNS token: \(LogRedaction.redactToken(apnsToken))"
        )
        Current.crashReporter.setUserProperty(value: LogRedaction.redactToken(apnsToken), name: "APNS Token")

        var tokenType: MessagingAPNSTokenType = .prod

        if Current.appConfiguration == .debug {
            tokenType = .sandbox
        }

        Messaging.messaging().setAPNSToken(deviceToken, type: tokenType)
    }

    func didReceiveRemoteNotification(
        userInfo: [AnyHashable: Any],
        fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
    ) {
        Messaging.messaging().appDidReceiveMessage(userInfo)

        firstly {
            // A remote push never rings by itself here: only calls `IncomingCallRouting` admitted (local push, or
            // `willPresent` in the foreground) reach CallKit.
            handleRemoteNotification(userInfo: IncomingCallRouting.notificationOnly(userInfo))
        }.done(
            completionHandler
        )
    }

    func localPushManager(
        _ manager: LocalPushManager,
        didReceiveRemoteNotification userInfo: [AnyHashable: Any]
    ) {
        handleRemoteNotification(userInfo: userInfo).cauterize()
    }

    private func handleRemoteNotification(userInfo: [AnyHashable: Any]) -> Guarantee<UIBackgroundFetchResult> {
        Current.Log.verbose("remote notification: \(LogRedaction.redactValues(in: userInfo))")

        return commandManager.handle(userInfo).map {
            UIBackgroundFetchResult.newData
        }.recover { _ in
            Guarantee<UIBackgroundFetchResult>.value(.failed)
        }
    }

    fileprivate func handleShortcutNotification(
        _ shortcutName: String,
        _ shortcutDict: [String: String]
    ) {
        var inputParams: CallbackURLKit.Parameters = shortcutDict
        inputParams["name"] = shortcutName

        Current.Log.verbose("Sending params in shortcut \(inputParams)")

        let eventName = "ios.shortcut_run"
        let deviceDict: [String: String] = [
            "sourceDevicePermanentID": AppConstants.PermanentID, "sourceDeviceName": UIDevice.current.name,
            "sourceDeviceID": Current.settingsStore.deviceID,
        ]
        var eventData: [String: Any] = ["name": shortcutName, "input": shortcutDict, "device": deviceDict]

        var successHandler: CallbackURLKit.SuccessCallback?

        if shortcutDict["ignore_result"] == nil {
            successHandler = { params in
                Current.Log.verbose("Received params from shortcut run \(String(describing: params))")
                eventData["status"] = "success"
                eventData["result"] = params?["result"]

                Current.Log.verbose("Success, sending data \(eventData)")

                when(fulfilled: Current.apis.map { api in
                    api.CreateEvent(eventType: eventName, eventData: eventData)
                }).catch { error in
                    Current.Log.error("Received error from createEvent during shortcut run \(error)")
                }
            }
        }

        let failureHandler: CallbackURLKit.FailureCallback = { error in
            eventData["status"] = "failure"
            eventData["error"] = error.XCUErrorParameters

            when(fulfilled: Current.apis.map { api in
                api.CreateEvent(eventType: eventName, eventData: eventData)
            }).catch { error in
                Current.Log.error("Received error from createEvent during shortcut run \(error)")
            }
        }

        let cancelHandler: CallbackURLKit.CancelCallback = {
            eventData["status"] = "cancelled"

            when(fulfilled: Current.apis.map { api in
                api.CreateEvent(eventType: eventName, eventData: eventData)
            }).catch { error in
                Current.Log.error("Received error from createEvent during shortcut run \(error)")
            }
        }

        do {
            try Manager.shared.perform(
                action: "run-shortcut",
                urlScheme: "shortcuts",
                parameters: inputParams,
                onSuccess: successHandler,
                onFailure: failureHandler,
                onCancel: cancelHandler
            )
        } catch let error as NSError {
            Current.Log.error("Running shortcut failed \(error)")

            eventData["status"] = "error"
            eventData["error"] = error.localizedDescription

            when(fulfilled: Current.apis.map { api in
                api.CreateEvent(eventType: eventName, eventData: eventData)
            }).catch { error in
                Current.Log.error("Received error from CallbackURLKit perform \(error)")
            }
        }
    }
}

extension NotificationManager: UNUserNotificationCenterDelegate {
    /// Where opening a notification takes the user: the URL it asks for, the entity it is about, or —
    /// when the tap has nothing else to do — the actions it carries. Split out of the delegate
    /// callback below, which only the system can call, so the routing can be exercised on its own.
    func handleOpenedNotification(
        content: UNNotificationContent,
        actionIdentifier: String,
        server: Server
    ) {
        if let url = content.urlString(forActionIdentifier: actionIdentifier) {
            Current.Log.info("launching URL \(url)")
            Current.sceneManager.appCoordinator.done {
                $0.open(from: .notification, server: server, urlString: url, isComingFromAppIntent: false)
            }
            return
        }

        guard actionIdentifier == UNNotificationDefaultActionIdentifier else { return }

        if let entityId = content.userInfo["entity_id"] as? String,
           let entityURL = AppConstants.openEntityDeeplinkURL(
               entityId: entityId,
               serverId: server.identifier.rawValue
           ) {
            // No tap action was specified, so open the notification's entity on the server it
            // came from.
            Current.Log.info("opening entity \(entityId) from notification tap")
            Current.sceneManager.appCoordinator.done { _ in
                URLOpener.shared.open(entityURL, options: [:], completionHandler: nil)
            }
            return
        }

        // Nothing was asked of this tap, and iOS keeps a notification's actions hidden until it is
        // pressed and held — offer them here so a tap is not a dead end.
        tapActionPresenter.present(for: content, server: server)
    }

    /// Answer, or a tap, on an incoming call shown as a notification opens the call's page, after the same check
    /// as on the CallKit path: only a page on the server that sent the call. Decline opens nothing. The event
    /// for the action is sent by the caller, as for any notification.
    func handleOpenedIncomingCall(content: UNNotificationContent, actionIdentifier: String, server: Server) {
        guard actionIdentifier == IncomingCallAction.answer.rawValue
            || actionIdentifier == UNNotificationDefaultActionIdentifier else {
            return
        }

        var userInfo = content.userInfo
        userInfo["webhook_id"] = server.info.connection.webhookID
        let url: String?
        switch IncomingCallRequest.parse(
            userInfo: userInfo,
            serverURLs: IncomingCallRouting.serverURLs(for: server),
            allowNotification: true
        ) {
        case let .success(request): url = request.url
        case .failure: url = nil
        }

        Current.sceneManager.appCoordinator.done { coordinator in
            if let url {
                coordinator.open(from: .notification, server: server, urlString: url, isComingFromAppIntent: false)
            } else {
                coordinator.open(server: server)
            }
        }
    }

    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        Messaging.messaging().appDidReceiveMessage(response.notification.request.content.userInfo)

        guard response.actionIdentifier != UNNotificationDismissActionIdentifier else {
            Current.Log.info("ignoring dismiss action for notification")
            completionHandler()
            return
        }

        #if DEBUG
        if response.actionIdentifier == NotificationSnoozeAction.debugTenSecondsActionIdentifier {
            Current.notificationDispatcher.reschedule(response.notification.request.content, after: 10)
            completionHandler()
            return
        }
        #endif

        // Snooze is an on-device-only convenience: reschedule a local re-delivery of the same
        // notification (so it keeps its snooze actions) and skip forwarding to Home Assistant.
        if let minutes = NotificationSnoozeAction.minutes(fromActionIdentifier: response.actionIdentifier) {
            Current.notificationDispatcher.reschedule(
                response.notification.request.content,
                after: TimeInterval(minutes) * 60
            )
            completionHandler()
            return
        }

        let userInfo = response.notification.request.content.userInfo

        Current.Log.verbose("User info in incoming notification \(userInfo) with response \(response)")

        // A tap must still run any HA command the notification carries. willPresent covers the
        // foreground path; this covers taps from the background/lock screen. Notably, a
        // `live_update` Live Activity start delivered over local push is handled by the
        // PushProvider extension (which can't touch ActivityKit), so without this a tap would
        // never start the activity. Fire-and-forget: it's independent of the tap routing below.
        // Except `incoming_call`: the notification is how that call reached the user, so tapping it or its
        // Answer and Decline actions must not ring the phone again. Those actions send their events below.
        if let hadict = userInfo["homeassistant"] as? [String: Any],
           (hadict["command"] as? String) != nil || (hadict["live_update"] as? Bool) == true,
           !IncomingCallRequest.isIncomingCallNotification(userInfo: userInfo) {
            commandManager.handle(userInfo).cauterize()
        }

        if Current.kiosk.settings.acceptRemoteCommands,
           KioskPushCommand(message: response.notification.request.content.body) == .showCamera,
           cameraEntityId(from: userInfo) != nil {
            openCamera(from: userInfo)
            completionHandler()
            return
        }

        guard let server = Current.servers.server(for: response.notification.request.content) else {
            Current.Log.info("ignoring push when unable to find server")
            completionHandler()
            return
        }

        if let shortcutDict = userInfo["shortcut"] as? [String: String],
           let shortcutName = shortcutDict["name"] {
            handleShortcutNotification(shortcutName, shortcutDict)
        }

        let content = response.notification.request.content
        if IncomingCallRequest.isIncomingCallNotification(userInfo: userInfo) {
            handleOpenedIncomingCall(content: content, actionIdentifier: response.actionIdentifier, server: server)
        } else {
            handleOpenedNotification(content: content, actionIdentifier: response.actionIdentifier, server: server)
        }

        if let info = HomeAssistantAPI.PushActionInfo(response: response) {
            Current.backgroundTask(withName: BackgroundTask.handlePushAction.rawValue) { _ in
                Current.api(for: server)?
                    .handlePushAction(for: info) ?? .init(error: HomeAssistantAPI.APIError.noAPIAvailable)
            }.catch(policy: .allErrors) { err in
                Current.Log.error("Error when handling push action: \(err)")
                NotificationActionFailureNotifier.notify(
                    actionTitle: NotificationActionFailureNotifier.actionTitle(
                        forActionIdentifier: response.actionIdentifier,
                        content: content,
                        server: server
                    )
                )
            }.finally {
                completionHandler()
            }
        } else {
            completionHandler()
        }
    }

    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        Messaging.messaging().appDidReceiveMessage(notification.request.content.userInfo)

        // Handle commands (including Live Activities) for foreground notifications.
        // didReceiveRemoteNotification handles background pushes via Firebase/APNs,
        // but willPresent fires when the app is in the foreground. Without this,
        // notifications received while the app is open would never trigger the
        // Live Activity handler.
        // A remote `incoming_call` received in the foreground rings through CallKit when the user switched that
        // on, instead of showing the banner; otherwise it is shown like any notification.
        let isIncomingCall = IncomingCallRequest.isIncomingCall(userInfo: notification.request.content.userInfo)
        if isIncomingCall {
            // Only the server the call names may ring: no fallback to the first server.
            let server = (notification.request.content.userInfo["webhook_id"] as? String)
                .flatMap { Current.servers.server(forWebhookID: $0) }
            if case let .callKit(request) = IncomingCallRouting.route(
                userInfo: notification.request.content.userInfo,
                server: server
            ) {
                // This delegate method is not guaranteed to run on the main queue; the controller is.
                DispatchQueue.main.async { [self] in
                    incomingCallController.report(request)
                }
                completionHandler([])
                return
            }
            // Otherwise it is presented below like any notification, `presentation_options` included, without
            // running its command.
        }

        // If a command is recognized, suppress the notification banner so the user
        // sees only the Live Activity (not a duplicate standard notification).
        if !isIncomingCall, let hadict = notification.request.content.userInfo["homeassistant"] as? [String: Any],
           (hadict["command"] as? String) != nil || (hadict["live_update"] as? Bool) == true {
            commandManager.handle(notification.request.content.userInfo).done {
                // Play the chime if the notification has sound (non-silent live update),
                // but never show a banner — the Live Activity widget is the visual feedback.
                let options: UNNotificationPresentationOptions = notification.request.content.sound != nil
                    ? [.sound]
                    : []
                completionHandler(options)
            }.catch { error in
                // Unknown command — fall through to normal banner presentation so the user isn't silently swallowed.
                if case NotificationCommandManager.CommandError.unknownCommand = error {
                    completionHandler([.badge, .sound, .list, .banner])
                } else {
                    completionHandler([])
                }
            }
            return
        }

        if notification.request.content.userInfo[XCGLogger.notifyUserInfoKey] != nil,
           UIApplication.shared.applicationState != .background {
            completionHandler([])
            return
        }

        if let options = kioskPushPresentationOptions(for: notification.request) {
            completionHandler(options)
            return
        }

        var methods: UNNotificationPresentationOptions = [.badge, .sound, .list, .banner]
        if let presentationOptions = notification.request.content.userInfo["presentation_options"] as? [String] {
            methods = []
            if presentationOptions.contains("sound") || notification.request.content.sound != nil {
                methods.insert(.sound)
            }
            if presentationOptions.contains("badge") {
                methods.insert(.badge)
            }
            if presentationOptions.contains("list") {
                methods.insert(.list)
            }
            if presentationOptions.contains("banner") {
                methods.insert(.banner)
            }
        }
        return completionHandler(methods)
    }

    /// Takes the request rather than the `UNNotification` wrapping it: everything here needs only the
    /// request, and unlike a notification a request can be built in tests.
    func kioskPushPresentationOptions(for request: UNNotificationRequest) -> UNNotificationPresentationOptions? {
        let content = request.content
        let message = content.body
        guard KioskPushCommand.isKioskCommand(message: message) else {
            return nil
        }

        let kioskSettings = Current.kiosk.settings
        guard kioskSettings.acceptRemoteCommands else {
            Current.Log.info("Ignoring kiosk remote command (disabled in settings): \(message)")
            return nil
        }

        guard let command = KioskPushCommand(message: message) else {
            Current.Log.warning("Unhandled kiosk push command, using default presentation: \(message)")
            return nil
        }

        performKioskCommand(command, userInfo: content.userInfo)

        // The command already ran above; the toast is only its visual confirmation, which the user can
        // switch off for a kiosk that should react silently.
        if #available(iOS 18, *),
           let toast = command.confirmationToast(id: request.identifier, settings: kioskSettings) {
            Task { @MainActor in
                ToastPresenter.shared.show(toast: toast, duration: 4)
            }
        }

        return []
    }

    private func performKioskCommand(_ command: KioskPushCommand, userInfo: [AnyHashable: Any]) {
        switch command {
        case .showScreensaver:
            Current.kiosk.requestScreensaver(.show)
        case .hideScreensaver:
            Current.kiosk.requestScreensaver(.hide)
        case .showCamera:
            openCamera(from: userInfo)
        case .hideCamera:
            hideCamera()
        case .setBrightness:
            if let level = command.level(from: userInfo) {
                setScreenBrightness(level)
            } else {
                Current.Log.error("Ignoring \(command.rawValue): missing or invalid level in payload")
            }
        case .setVolume:
            if let level = command.level(from: userInfo) {
                setSystemVolume(level)
            } else {
                Current.Log.error("Ignoring \(command.rawValue): missing or invalid volume in payload")
            }
        case .setScreensaverMode:
            if let mode = command.screensaverMode(from: userInfo) {
                Current.kiosk.setScreensaverMode(mode)
            } else {
                Current.Log.error("Ignoring \(command.rawValue): missing or invalid mode in payload")
            }
        case .setScreensaverBrightness:
            if let level = command.level(from: userInfo) {
                Current.kiosk.setScreensaverDimLevel(Double(level))
            } else {
                Current.Log.error("Ignoring \(command.rawValue): missing or invalid level in payload")
            }
        case .reload:
            Current.sceneManager.webViewControllerPromise.done { $0.refresh() }
        case .defaultDashboard:
            returnToKioskDefault()
        }
    }

    /// Returns the kiosk to its configured server and dashboard. If the kiosk is pinned to a server
    /// other than the one on screen, switching to it rebuilds the web view (which loads the kiosk
    /// dashboard on creation); otherwise the current web view navigates to the configured dashboard.
    /// Mirrors `OnboardingStateObservable.applyKioskTarget(_:)`.
    private func returnToKioskDefault() {
        let serverId = Current.kioskSettings.serverId
        Current.sceneManager.webViewControllerPromise.done { webViewController in
            if let serverId, serverId != webViewController.server.identifier.rawValue,
               let server = Current.servers.server(forServerIdentifier: serverId) {
                Current.sceneManager.appCoordinator.done { $0.open(server: server) }
            } else {
                webViewController.applyKioskDashboard()
            }
        }
    }

    public func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        openSettingsFor notification: UNNotification?
    ) {
        let rootView = NavigationView {
            NotificationSettingsView(showsDoneButton: true)
        }
        .navigationViewStyle(.stack)
        let hostingController = rootView.embeddedInHostingController()

        Current.sceneManager.appCoordinator.done {
            var rootViewController = $0.window?.rootViewController
            if let navigationController = rootViewController as? UINavigationController {
                rootViewController = navigationController.viewControllers.first
            }
            rootViewController?.dismiss(animated: false, completion: {
                rootViewController?.present(hostingController, animated: true, completion: nil)
            })
        }
    }
}

extension NotificationManager: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        let currentToken = Current.settingsStore.pushID
        let loggableCurrent = currentToken.map { LogRedaction.redactToken($0) } ?? "(null)"
        let loggableNew = fcmToken.map { LogRedaction.redactToken($0) } ?? "(null)"

        Current.Log.info("Firebase registration token refreshed, new token: \(loggableNew)")

        if currentToken != fcmToken {
            Current.Log.warning("FCM token has changed from \(loggableCurrent) to \(loggableNew)")
        }

        Current.crashReporter.setUserProperty(value: fcmToken, name: "FCM Token")
        Current.settingsStore.pushID = fcmToken

        Current.backgroundTask(withName: BackgroundTask.notificationManagerDidReceiveRegistrationToken.rawValue) { _ in
            when(fulfilled: Current.apis.map { api in
                api.updateRegistration()
            })
        }.cauterize()
    }
}
