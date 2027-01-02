import CallbackURLKit
import FirebaseMessaging
import Foundation
#if os(iOS)
import MediaPlayer
#endif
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

        #if targetEnvironment(simulator) || os(macOS)
        // Neither the simulator nor a Mac has an app push provider to hand the connection to, so the app
        // keeps it open itself.
        return NotificationManagerLocalPushInterfaceDirect(delegate: self)
        #else
        if Current.isMac {
            return NotificationManagerLocalPushInterfaceDirect(delegate: self)
        } else {
            return NotificationManagerLocalPushInterfaceExtension()
        }
        #endif
    }()

    var commandManager = NotificationCommandManager()

    /// Offers a notification's own actions when a plain tap on it has nothing else to do.
    let tapActionPresenter = NotificationTapActionPresenter()

    #if os(iOS)
    /// Hidden, off-screen volume view; `MPVolumeView` only drives the hardware volume while in a window.
    private lazy var volumeControlView = MPVolumeView(frame: CGRect(x: -2000, y: -2000, width: 1, height: 1))
    #endif

    override init() {
        super.init()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(didBecomeActive),
            name: AppLifecycle.didBecomeActiveNotification,
            object: nil
        )
    }

    func setupNotifications() {
        UNUserNotificationCenter.current().delegate = self
        NotificationCategoryRegistrar.register()
        _ = localPushManager
        if Manager.shared.callbackURLScheme == nil {
            Manager.shared.callbackURLScheme = Manager.urlSchemes?.first
        }
    }

    @objc private func didBecomeActive() {
        if Current.settingsStore.clearBadgeAutomatically {
            AppIconBadge.application.clear()
        }
        localPushManager.scheduleAppOpenLocalPushRetries()
        #if os(iOS) && !targetEnvironment(macCatalyst)
        if #available(iOS 17.2, macOS 14.2, *) {
            // Catch ends and starts enqueued by the extension while the app was suspended.
            LiveActivityPendingEndObserver.drain()
            LiveActivityPendingStartObserver.drain()
        }
        #endif
    }

    /// Scene manager used to look up the target dashboard window for kiosk push commands.
    /// Injectable so tests can isolate multi-window Catalyst resolution without touching the app singleton.
    var kioskSceneManager: () -> SceneManager = { Current.sceneManager }

    /// On Mac a command needs a live dashboard window. On iOS wait for whichever frontend starts
    /// first, including the native home, which has no web view.
    private func withKioskFrontend(_ body: @escaping (any WebFrontend) -> Void) {
        Task { @MainActor [weak self] in
            guard let sceneManager = self?.kioskSceneManager() else { return }
            if Current.isMac {
                guard let controller = sceneManager.preferredWebViewController else {
                    Current.Log.info("Ignoring kiosk command: no live dashboard window")
                    return
                }
                body(controller)
            } else {
                sceneManager.withFrontend(body)
            }
        }
    }

    private func openCamera(from userInfo: [AnyHashable: Any]?) {
        guard let entityId = cameraEntityId(from: userInfo) else {
            Current.Log.error("Received kiosk_show_camera command without a valid camera entity_id")
            return
        }

        // Over whichever frontend is on screen: the web view, or the app's own pages.
        withKioskFrontend { [weak self] frontend in
            guard let self else { return }
            let server = cameraServer(from: userInfo, fallback: frontend.server)
            frontend.cameraOverlayPresenter.show(entityId: entityId, server: server, on: frontend)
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
        withKioskFrontend { frontend in
            frontend.cameraOverlayPresenter.hide(on: frontend)
        }
    }

    /// A Mac's display brightness is not the app's to set, so the command is accepted and does nothing there.
    private func setScreenBrightness(_ level: Float) {
        #if os(iOS)
        let clamped = CGFloat(min(max(level, 0), 1))
        DispatchQueue.main.async {
            Current.kiosk.setScreenBrightness(clamped)
            Current.Log.info("Kiosk set screen brightness to \(clamped)")
        }
        #else
        Current.Log.info("Ignoring kiosk brightness command, the screen brightness cannot be set on a Mac")
        #endif
    }

    /// A Mac has no volume view to drive the system volume through, so the command is accepted and does
    /// nothing there.
    private func setSystemVolume(_ level: Float) {
        #if os(iOS)
        let clamped = min(max(level, 0), 1)
        Current.sceneManager.withFrontend { [weak self] frontend in
            guard let self else { return }
            if volumeControlView.superview == nil {
                // The volume view only has to be in a view hierarchy: the web view's, or the
                // window's where the app's own pages are the frontend.
                let host = (frontend as? UIViewController)?.view ?? frontend.presentationWindow
                host?.addSubview(volumeControlView)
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
        }
        #else
        Current.Log.info("Ignoring kiosk volume command, the system volume cannot be set on a Mac")
        #endif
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
        #if os(macOS)
        Current.Log.verbose("Calling NSApplication.shared.registerForRemoteNotifications()")
        NSApplication.shared.registerForRemoteNotifications()
        #else
        Current.Log.verbose("Calling UIApplication.shared.registerForRemoteNotifications()")
        UIApplication.shared.registerForRemoteNotifications()
        #endif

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

    #if os(iOS)
    func didReceiveRemoteNotification(
        userInfo: [AnyHashable: Any],
        fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
    ) {
        Messaging.messaging().appDidReceiveMessage(userInfo)

        firstly {
            handleRemoteNotification(userInfo: userInfo)
        }.done { handled in
            completionHandler(handled ? .newData : .failed)
        }
    }
    #else
    /// AppKit hands over a remote notification without asking for a fetch result: a Mac app is never woken
    /// in the background to fetch, so there is nobody to report one to.
    func didReceiveRemoteNotification(userInfo: [String: Any]) {
        Messaging.messaging().appDidReceiveMessage(userInfo)

        handleRemoteNotification(userInfo: userInfo).cauterize()
    }
    #endif

    func localPushManager(
        _ manager: LocalPushManager,
        didReceiveRemoteNotification userInfo: [AnyHashable: Any]
    ) {
        handleRemoteNotification(userInfo: userInfo).cauterize()
    }

    func localPushManager(
        _ manager: LocalPushManager,
        shouldSuppressNotification content: UNNotificationContent,
        identifier: String
    ) -> Bool {
        handleKioskPushCommand(
            identifier: identifier,
            body: content.body,
            userInfo: content.userInfo
        ) != nil
    }

    /// Runs the command the notification carries, resolving to whether it was handled.
    private func handleRemoteNotification(userInfo: [AnyHashable: Any]) -> Guarantee<Bool> {
        Current.Log.verbose("remote notification: \(LogRedaction.redactValues(in: userInfo))")

        return commandManager.handle(userInfo).map {
            true
        }.recover { _ in
            Guarantee<Bool>.value(false)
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
            "sourceDevicePermanentID": AppConstants.PermanentID,
            "sourceDeviceName": Current.device.deviceName(),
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

        // An alert the app posted itself (see `ServerAlerter`) belongs to no server: open its link, which
        // is external, so it needs no frontend window.
        if let alertURL = ServerAlerter.notificationURL(from: response.notification.request.content) {
            URLOpener.shared.open(alertURL, options: [:], completionHandler: nil)
            completionHandler()
            return
        }

        let userInfo = response.notification.request.content.userInfo

        Current.Log.verbose(
            "User info in incoming notification \(LogRedaction.redactValues(in: userInfo)) " +
                "with action \(response.actionIdentifier)"
        )

        // A tap must still run any HA command the notification carries. willPresent covers the
        // foreground path; this covers taps from the background/lock screen. Notably, a
        // `live_update` Live Activity start delivered over local push is handled by the
        // PushProvider extension (which can't touch ActivityKit), so without this a tap would
        // never start the activity. Fire-and-forget: it's independent of the tap routing below.
        if let hadict = userInfo["homeassistant"] as? [String: Any],
           (hadict["command"] as? String) != nil || (hadict["live_update"] as? Bool) == true {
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
        handleOpenedNotification(content: content, actionIdentifier: response.actionIdentifier, server: server)

        if let info = HomeAssistantAPI.PushActionInfo(response: response) {
            Current.backgroundTask(withName: BackgroundTask.handlePushAction.rawValue) { _ in
                Current.api(for: server)?
                    .handlePushAction(for: info) ?? .init(error: HomeAssistantAPI.APIError.noAPIAvailable)
            }.catch(policy: .allErrors) { err in
                Current.Log.error("Error when handling push action: \(err)")
                NotificationActionFailureNotifier.notify(
                    actionTitle: NotificationActionFailureNotifier.actionTitle(
                        forActionIdentifier: response.actionIdentifier,
                        content: content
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

        // A security alert posted while the app is open already shows as a toast: its banner would only
        // cover it, so it goes straight to Notification Center.
        if ServerAlerter.notificationURL(from: notification.request.content) != nil {
            completionHandler([.list])
            return
        }

        // Handle commands (including Live Activities) for foreground notifications.
        // didReceiveRemoteNotification handles background pushes via Firebase/APNs,
        // but willPresent fires when the app is in the foreground. Without this,
        // notifications received while the app is open would never trigger the
        // Live Activity handler.
        // If a command is recognized, suppress the notification banner so the user
        // sees only the Live Activity (not a duplicate standard notification).
        if let hadict = notification.request.content.userInfo["homeassistant"] as? [String: Any],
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
           ApplicationState.current != .background {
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
        handleKioskPushCommand(
            identifier: request.identifier,
            body: request.content.body,
            userInfo: request.content.userInfo
        )
    }

    private func handleKioskPushCommand(
        identifier: String,
        body message: String,
        userInfo: [AnyHashable: Any]
    ) -> UNNotificationPresentationOptions? {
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

        guard command.isSupported() else {
            Current.Log.info("Ignoring unsupported kiosk command on this platform: \(command.rawValue)")
            return []
        }

        performKioskCommand(command, userInfo: userInfo)

        // The command already ran above; the toast is only its visual confirmation, which the user can
        // switch off for a kiosk that should react silently.
        if #available(iOS 18, macOS 15, *),
           let toast = command.confirmationToast(id: identifier, settings: kioskSettings) {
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
        case .setKeepScreenOn:
            if let enabled = command.isEnabled(from: userInfo) {
                Current.kiosk.setKeepScreenOn(enabled)
            } else {
                Current.Log.error("Ignoring \(command.rawValue): missing or invalid enabled in payload")
            }
        case .reload:
            withKioskFrontend { $0.refresh() }
        case .defaultDashboard:
            returnToKioskDefault()
        }
    }

    /// Returns the kiosk to its configured server and dashboard. Dismisses any camera overlay first
    /// so the dashboard is visible immediately. If the kiosk is pinned to a server other than the one
    /// on screen, switching to it rebuilds the web view (which loads the kiosk dashboard on creation);
    /// otherwise the current web view navigates to the configured dashboard.
    /// Mirrors `OnboardingStateObservable.applyKioskTarget(_:)`.
    private func returnToKioskDefault() {
        let serverId = Current.kioskSettings.serverId
        withKioskFrontend { frontend in
            frontend.cameraOverlayPresenter.hide(on: frontend)
            if let serverId, serverId != frontend.server.identifier.rawValue,
               let server = Current.servers.server(forServerIdentifier: serverId) {
                Current.sceneManager.appCoordinator(for: frontend.presentationWindow?.windowScene)
                    .done { $0.open(server: server) }
            } else if let webViewController = frontend as? WebViewController {
                webViewController.applyKioskDashboard()
            } else {
                // The app's own pages have no kiosk dashboard of their own: they go back to where
                // they open.
                frontend.navigateToRoot()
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

        #if os(macOS)
        Current.sceneManager.appCoordinator.done { coordinator in
            coordinator.dismissPresentedContent {
                coordinator.present(hostingController)
            }
        }
        #else
        Current.sceneManager.appCoordinator.done {
            var rootViewController = $0.window?.rootViewController
            if let navigationController = rootViewController as? UINavigationController {
                rootViewController = navigationController.viewControllers.first
            }
            rootViewController?.dismiss(animated: false, completion: {
                rootViewController?.present(hostingController, animated: true, completion: nil)
            })
        }
        #endif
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
