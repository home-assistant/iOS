import CoreBluetooth
import CoreLocation
import CoreMotion
import Dependencies
import Foundation
import GRDB
import HAKit
import os
import PromiseKit
import UserNotifications
import XCGLogger

public enum AppConfiguration: Int, CaseIterable, CustomStringConvertible, Equatable {
    case fastlaneSnapshot
    case debug
    case release

    public var description: String {
        switch self {
        case .fastlaneSnapshot:
            return "fastlane"
        case .debug:
            return "debug"
        case .release:
            return "release"
        }
    }
}

private let underlyingWasSetUp = OSAllocatedUnfairLock(initialState: false)
private var underlyingCurrent = AppEnvironment()

private enum AppEnvironmentDependencyKey: DependencyKey {
    static var liveValue: AppEnvironment { underlyingCurrent }
    // Tests share the global instance so pre-bridge semantics are preserved;
    // suites opt into an isolated environment via `withCurrent`.
    static var testValue: AppEnvironment { underlyingCurrent }
}

public extension DependencyValues {
    /// The app's operating environment. Prefer `@Dependency(\.environment)` over `Current` in new code.
    var environment: AppEnvironment {
        get {
            let result = self[AppEnvironmentDependencyKey.self]
            // one-time setup applies only to the global environment; scoped overrides are
            // responsible for their own configuration.
            // we only want to run setup once, but we _must_ have 'Current' work during it to allow 'Current'
            // to be reentrant, which is a requirement for touching things like Log but also touching more
            // unexpected things like accessing any L10n helper value, which funnels through Current as well.
            // so this is a test-and-set: the flag flips inside the lock, but setup() runs outside it.
            if result === underlyingCurrent {
                let needsSetup = underlyingWasSetUp.withLock { wasSetUp -> Bool in
                    if wasSetUp {
                        return false
                    }
                    wasSetUp = true
                    return true
                }
                if needsSetup {
                    result.setup()
                }
            }
            return result
        }
        set { self[AppEnvironmentDependencyKey.self] = newValue }
    }
}

public var Current: AppEnvironment {
    // resolved through the dependency system so `withCurrent`/`withDependencies` can override it
    // task-locally; outside any override this is the process-wide global, exactly as before.
    @Dependency(\.environment) var environment
    return environment
}

/// Runs `operation` with `Current` (and `@Dependency(\.environment)`) resolving to `environment`,
/// including in structured-concurrency child tasks spawned inside it. `Task.detached` and work that
/// hops to a dispatch queue or PromiseKit callback do not inherit the override and fall back to the
/// global environment.
public func withCurrent<R>(
    _ environment: AppEnvironment,
    operation: () throws -> R
) rethrows -> R {
    try withDependencies {
        $0.environment = environment
    } operation: {
        try operation()
    }
}

/// Async variant of the synchronous `withCurrent`.
public func withCurrent<R>(
    _ environment: AppEnvironment,
    operation: () async throws -> R
) async rethrows -> R {
    try await withDependencies {
        $0.environment = environment
    } operation: {
        try await operation()
    }
}

/// The current "operating envrionment" the app. Implementations can be swapped out to facilitate better
/// unit tests.
public class AppEnvironment {
    /// Process-wide logging hooks. They are installed once, by whichever environment is created first
    /// (the global one in the app), so the fresh environments tests create concurrently through
    /// `makeIsolated()` do not rewrite these globals while other threads read them.
    private static let installProcessWideLogging: Void = {
        PromiseKit.conf.logHandler = { event in
            Current.Log.info {
                switch event {
                case .waitOnMainThread:
                    return "PromiseKit: warning: `wait()` called on main thread!"
                case .pendingPromiseDeallocated:
                    return "PromiseKit: warning: pending promise deallocated"
                case .pendingGuaranteeDeallocated:
                    return "PromiseKit: warning: pending guarantee deallocated"
                case let .cauterized(error):
                    return "PromiseKit:cauterized-error: \(error)"
                }
            }
        }

        HAGlobal.log = { level, log in
            let string = "WebSocket: \(LogRedaction.redactWebSocket(log).replacingOccurrences(of: "\n", with: " "))"

            switch level {
            case .info: Current.Log.info(string)
            case .error: Current.Log.error(string)
            }
        }
    }()

    init() {
        _ = Self.installProcessWideLogging

        Self.shareEndToEndConfiguration(from: .standard, in: UserDefaults(suiteName: AppConstants.AppGroupID)!)

        // Lets the end-to-end tests relaunch as another device; only honored in their configuration.
        if isFastlaneSnapshot,
           let vendorID = UserDefaults(suiteName: AppConstants.AppGroupID)!.string(forKey: "E2E_VENDOR_IDENTIFIER"),
           !vendorID.isEmpty {
            device.identifierForVendor = { vendorID }
        }

        if isFastlaneSnapshot,
           let path = UserDefaults(suiteName: AppConstants.AppGroupID)!.string(forKey: "E2E_CLIENT_CERTIFICATE_FILE"),
           !path.isEmpty {
            self.e2eClientCertificateFile = URL(fileURLWithPath: path)
        }
    }

    func setup() {
        _ = Current // just to make sure we don't crash for this case

        // Point the HANetworking package's injected environment at the real `Current` services. The
        // package can't import HACore (cycle), so it reads these through `HANetworkingEnvironment`.
        HANetworkingEnvironment.current.log = .init(
            error: { Current.Log.error($0) },
            warning: { Current.Log.warning($0) },
            info: { Current.Log.info($0) },
            verbose: { Current.Log.verbose($0) },
            debug: { Current.Log.debug($0) }
        )
        HANetworkingEnvironment.current.date = { Current.date() }
        HANetworkingEnvironment.current.isMac = Current.isMac
        HANetworkingEnvironment.current.isAppExtension = { Current.isAppExtension }
        HANetworkingEnvironment.current.connectivity = .init(
            refreshNetworkInformation: { await Current.connectivity.refreshNetworkInformation() },
            currentNetworkState: { await Current.connectivity.currentNetworkState() },
            lastKnownNetworkState: { Current.connectivity.lastKnownNetworkState() }
        )
        #if !os(watchOS)
        HANetworkingEnvironment.current.refreshAppDatabase = { server, forceUpdate, showProgress in
            Current.appDatabaseUpdater.update(server: server, forceUpdate: forceUpdate, showProgress: showProgress)
        }
        #endif
        HANetworkingEnvironment.current.prefs = Current.settingsStore.prefs
        HANetworkingEnvironment.current.database = { Current.database() }
        HANetworkingEnvironment.current.bundleID = AppConstants.BundleID
        HANetworkingEnvironment.current.defaultServerName = ServerInfo.defaultName
        HANetworkingEnvironment.current.isDebug = Current.appConfiguration == .debug
        HANetworkingEnvironment.current.handleReauthenticationRequired = { server, statusCode, errorDescription in
            Current.clientEventStore.addEvent(ClientEvent(
                text: "Refresh token is invalid, notifying user",
                type: .networkRequest,
                payload: ["error": errorDescription]
            ))
            Current.modelManager.unsubscribe()
            Current.api(for: server)?.connection.disconnect()
            #if os(watchOS)
            server.endWatchSession()
            #endif
            Current.onboardingObservation.needed(.unauthenticated(server.identifier.rawValue, statusCode))
        }

        // Point the HADesignSystemKit package's injected environment at the app's localized strings and
        // constants. Like HANetworking, the package can't import Shared (cycle), so it reads these
        // through `HADesignSystemEnvironment`.
        HADesignSystemEnvironment.current.strings = with(.init()) {
            $0.collapsibleViewCollapse = L10n.Component.CollapsibleView.collapse
            $0.collapsibleViewExpand = L10n.Component.CollapsibleView.expand
            $0.privacyLabel = L10n.privacyLabel
            $0.reportIssueButtonTitle = L10n.Experimental.Badge.ReportIssueButton.title
            $0.tipPrefix = L10n.Component.Tip.prefix
            $0.dismissAlert = L10n.Component.Alert.dismiss
            $0.removeChip = L10n.Component.Chip.remove
            $0.previousPeriod = L10n.Component.EnergyPeriod.previous
            $0.nextPeriod = L10n.Component.EnergyPeriod.next
            $0.compareWithPreviousPeriod = L10n.Component.EnergyPeriod.compare
            $0.moreInformation = L10n.Component.moreInformation
            $0.clearValue = L10n.Component.TimeInput.clear
            $0.never = L10n.Component.AbsoluteTime.never
            $0.qrCode = L10n.Component.QrCode.label
            $0.qrCodeFailed = L10n.Component.QrCode.failed
            $0.retry = L10n.Component.QrScanner.retry
            $0.enterCodeManually = L10n.Component.QrScanner.manualInput
            $0.submit = L10n.Component.QrScanner.submit
            $0.allDay = L10n.Component.Calendar.allDay
            $0.previousMonth = L10n.Component.CalendarMonth.previousMonth
            $0.nextMonth = L10n.Component.CalendarMonth.nextMonth
            $0.calendarDayHasEvents = L10n.Component.CalendarMonth.hasEvents
            $0.showMore = L10n.Component.Distribution.showMore
            $0.showLess = L10n.Component.Distribution.showLess
            $0.previousTrack = L10n.Component.MediaControl.previous
            $0.nextTrack = L10n.Component.MediaControl.next
            $0.play = L10n.Component.MediaControl.play
            $0.pause = L10n.Component.MediaControl.pause
            $0.deleteDigit = L10n.Component.AlarmPanel.delete
            $0.moreSaturation = L10n.Component.ColorPicker.moreSaturation
            $0.lessSaturation = L10n.Component.ColorPicker.lessSaturation
            $0.adjustLowerTarget = L10n.Component.CircularSlider.adjustLower
            $0.adjustUpperTarget = L10n.Component.CircularSlider.adjustUpper
            $0.decrease = L10n.Component.CircularSlider.decrease
            $0.increase = L10n.Component.CircularSlider.increase
            $0.toggle = L10n.Component.StateToggle.toggle
            $0.turnOn = L10n.Component.StateToggle.turnOn
            $0.turnOff = L10n.Component.StateToggle.turnOff
            $0.lock = L10n.Component.Lock.lock
            $0.unlock = L10n.Component.Lock.unlock
            $0.openDoor = L10n.Component.Lock.openDoor
            $0.openDoorConfirm = L10n.Component.Lock.openDoorConfirm
            $0.openDoorDone = L10n.Component.Lock.openDoorDone
            $0.shuffle = L10n.Component.MediaControl.shuffle
            $0.repeatMode = L10n.Component.MediaControl.repeatMode
            $0.repeatOff = L10n.Component.MediaControl.repeatOff
            $0.repeatAll = L10n.Component.MediaControl.repeatAll
            $0.repeatOne = L10n.Component.MediaControl.repeatOne
            $0.stop = L10n.Component.MediaControl.stop
            $0.mute = L10n.Component.MediaControl.mute
            $0.unmute = L10n.Component.MediaControl.unmute
            $0.volume = L10n.Component.MediaControl.volume
            $0.volumeDown = L10n.Component.MediaControl.volumeDown
            $0.volumeUp = L10n.Component.MediaControl.volumeUp
            $0.trackPosition = L10n.Component.MediaControl.trackPosition
            $0.timerStart = L10n.Component.Timer.start
            $0.timerSet = L10n.Component.Timer.setDuration
            $0.timerPause = L10n.Component.Timer.pause
            $0.timerCancel = L10n.Component.Timer.cancel
            $0.timerFinish = L10n.Component.Timer.finish
            $0.updateInstall = L10n.Component.Update.install
            $0.updateSkip = L10n.Component.Update.skip
            $0.updateClearSkipped = L10n.Component.Update.clearSkipped
            $0.updateReleaseAnnouncement = L10n.Component.Update.releaseAnnouncement
            $0.coverPositionMode = L10n.Component.Cover.positionMode
            $0.coverButtonsMode = L10n.Component.Cover.buttonsMode
            $0.lightBrightness = L10n.Component.Light.brightness
            $0.lightColor = L10n.Component.Light.color
            $0.lightColorTemperature = L10n.Component.Light.colorTemperature
            $0.lightSetWhite = L10n.Component.Light.setWhite
            $0.sceneActivate = L10n.Component.Scene.activate
            $0.vacuumCleaning = L10n.Component.Vacuum.cleaning
            $0.vacuumByArea = L10n.Component.Vacuum.byArea
            $0.showPassword = L10n.Component.Form.showPassword
            $0.hidePassword = L10n.Component.Form.hidePassword
            $0.add = L10n.Component.Form.add
            $0.search = L10n.Component.Form.search
            $0.noMatchingItems = L10n.Component.Form.noMatchingItems
            // A format the component fills in with what was typed.
            $0.useCustomValue = L10n.Component.Form.useCustomValue("%@")
        }
        HADesignSystemEnvironment.current.reportIssueURL = AppConstants.WebURLs.issues
        #if os(iOS)
        // The design system's controls are felt through the app's own generator, which a test
        // can replace.
        HADesignSystemEnvironment.current.playHaptic = { haptic in
            switch haptic {
            case .tap, .toggle: Current.impactFeedback.impactOccurred(style: .light)
            case .step: Current.impactFeedback.selectionChanged()
            case .limit: Current.impactFeedback.impactOccurred(style: .rigid)
            case .success: Current.impactFeedback.notificationOccurred(.success)
            case .failure: Current.impactFeedback.notificationOccurred(.error)
            case .warning: Current.impactFeedback.notificationOccurred(.warning)
            }
        }
        // Readied when a touch goes down, so that the haptic is felt as the tap ends.
        HADesignSystemEnvironment.current.prepareHaptics = {
            Current.impactFeedback.prepare()
        }
        #endif

        (crashReporter as? CrashReporterImpl)?.setup()
        (servers as? ServerManagerImpl)?.setup()
        LogRedactionServerObserver.shared.start(observing: servers)
    }

    /// A fresh environment for one test, meant to be resolved through `withCurrent` so what the test
    /// assigns to it never reaches the global instance another test may be reading at that moment.
    ///
    /// Every member starts from its default implementation, as the global one does before
    /// `setup()` runs, except the ones wrapping a resource the process can only hold once: those
    /// are shared with the global environment rather than created again.
    public static func makeIsolated() -> AppEnvironment {
        let environment = AppEnvironment()
        // Background URL session identifiers cannot be reused, so a second WebhookManager would
        // compete with the first for the same sessions.
        environment.webhooks = underlyingCurrent.webhooks
        return environment
    }

    /// Crash reporting and related metadata gathering
    public var crashReporter: CrashReporter = CrashReporterImpl()

    /// Provides current Date
    public var date: () -> Date = Date.init
    public var calendar: () -> Calendar = { Calendar.autoupdatingCurrent }
    var locale: () -> Locale = { .current }

    /// Provides the Client Event store used for local logging.
    public var clientEventStore: ClientEventStoreProtocol = ClientEventStore()

    /// Provides the store that records received notifications for the in-app history.
    public var notificationHistoryStore: NotificationHistoryStoreProtocol = NotificationHistoryStore()

    public var database: () -> DatabaseQueue = {
        // App Intents can run in a background-woken process without a foreground transition,
        // leaving the DB suspended; resume it here so accesses don't abort mid-shortcut. While
        // backgrounded the resume is protected by an expiring activity that re-suspends GRDB
        // before the process freezes, so no access is caught holding the app-group SQLite file
        // lock (0xdead10cc).
        AppDatabaseSuspension.shared.resumeForAccess()
        return .appDatabase
    }

    public var watchConfig: () throws -> WatchConfig? = {
        try WatchConfig.config()
    }

    public var customWidgets: () throws -> [CustomWidget] = {
        try CustomWidget.widgets() ?? []
    }

    public var carPlayConfig: () throws -> CarPlayConfig? = {
        try CarPlayConfig.config()
    }

    public var appIconShortcutConfig: () throws -> AppIconShortcutConfig? = {
        try AppIconShortcutConfig.config()
    }

    public var magicItemProvider: () -> MagicItemProviderProtocol = {
        MagicItemProvider()
    }

    public var appEntitiesModel: () -> AppEntitiesModelProtocol = {
        AppEntitiesModel.shared
    }

    public var areasProvider: () -> AreasServiceProtocol = {
        AreasService.shared
    }

    public var entityComponentIcons: () -> EntityComponentIconsProviderProtocol = {
        EntityComponentIconsService.shared
    }

    /// The frontend theme captured from the web view, for drawing native screens in the user's colors.
    public var frontendTheme: () -> FrontendThemeProviderProtocol = {
        FrontendThemeProvider.shared
    }

    public var calendarsModel: () -> HACalendarsModelProtocol = {
        HACalendarsModel.shared
    }

    /// APNs environment string for token reporting. "sandbox" in DEBUG builds, "production" otherwise.
    /// TestFlight uses distribution signing and routes through the production APNs endpoint.
    public var apnsEnvironment: String {
        #if DEBUG
        return "sandbox"
        #else
        return "production"
        #endif
    }

    #if !os(watchOS)
    #if os(iOS) && !targetEnvironment(macCatalyst)
    /// Call `_ = Current.liveActivityRegistry` on the main thread at launch (before any
    /// background thread can access it) to avoid a lazy-init race between concurrent callers.
    public lazy var liveActivityRegistry: LiveActivityRegistryProtocol? = {
        if #available(iOS 17.2, macOS 14.2, *) {
            return LiveActivityRegistry()
        }
        return nil
    }()
    #endif

    public var appDatabaseUpdater: AppDatabaseUpdaterProtocol = AppDatabaseUpdater.shared

    public var panelsUpdater: PanelsUpdaterProtocol = PanelsUpdater.shared

    /// Asks iOS for the permissions the given sensors need, at the moment the user switches them on.
    ///
    /// Sensors are opt-in, so the toggle is the only place the app learns someone wants one. The app
    /// points this at `SensorPermissionRequester`; everywhere else, tests included, it does nothing.
    public var requestSensorPermissions: ([String]) -> Void = { _ in }

    public var impactFeedback: ImpactFeedbackGeneratorProtocol = ImpactFeedbackGenerator()

    #if os(macOS)
    /// Answered from the main thread, which `isActive` belongs to; a caller on another thread waits for it.
    public lazy var isForegroundApp = {
        if Thread.isMainThread {
            return NSApplication.shared.isActive
        }
        return DispatchQueue.main.sync { NSApplication.shared.isActive }
    }
    #else
    /// Wrapper around UIApplication for use in shared framework
    public var application: (() -> UIApplication)?

    // TODO: Modernization - `UIScreen.main` is deprecated. Brightness belongs to the screen of the window
    // asking for it (`view.window?.windowScene?.screen`); thread that screen in from callers that have a
    // window instead of resolving it here.
    /// Wrapper around UIScreen.main.brightness for testability
    public var screenBrightness: () -> CGFloat = { UIScreen.main.brightness }
    public var setScreenBrightness: (CGFloat) -> Void = { UIScreen.main.brightness = $0 }

    public lazy var isForegroundApp = {
        self.application?().applicationState == .active
    }

    #endif
    #endif

    public var style: Style = .init()

    public var servers: ServerManager = ServerManagerImpl()

    // Thread-safe wrapper for the API cache. AppIntents (e.g. ScriptAppIntent,
    // SwitchIntent) run on arbitrary threads and can call api(for:) concurrently,
    // so unprotected dictionary access causes memory corruption in extensions.
    private var cachedApisLock = NSLock()
    private var _cachedApis = [Identifier<Server>: HomeAssistantAPI]()
    public var cachedApis: [Identifier<Server>: HomeAssistantAPI] {
        get {
            cachedApisLock.lock()
            defer { cachedApisLock.unlock() }
            return _cachedApis
        }
        set {
            cachedApisLock.lock()
            defer { cachedApisLock.unlock() }
            _cachedApis = newValue
        }
    }

    /// Thread-safe single-key insertion into the API cache.
    /// Prefer this over `cachedApis[id] = api` which involves a
    /// non-atomic get→mutate→set cycle on the computed property.
    public func setCachedApi(_ api: HomeAssistantAPI, for identifier: Identifier<Server>) {
        cachedApisLock.lock()
        defer { cachedApisLock.unlock() }
        _cachedApis[identifier] = api
    }

    /// Evicts cached API instances so they are rebuilt on next access. Needed when a server's
    /// connection configuration changes in a way that affects the URLSession delegates created at
    /// `HomeAssistantAPI` init time — e.g. when an mTLS client certificate is added or removed.
    public func resetAPICache(for identifiers: [Identifier<Server>]) {
        cachedApisLock.lock()
        defer { cachedApisLock.unlock() }
        for identifier in identifiers {
            _cachedApis[identifier] = nil
        }
    }

    public var apis: [HomeAssistantAPI] { servers.all.compactMap(api(for:)) }

    private var lastActiveURLForServer = [Identifier<Server>: URL?]()
    public func api(for server: Server) -> HomeAssistantAPI? {
        // Evaluated against cached network information: this is only a "has any usable URL" check,
        // and refreshing here would force every caller to be async.
        guard server.info.connection.evaluateActiveURL() != nil else {
            return nil
        }

        // Use the same lock to make the read-check-write atomic
        cachedApisLock.lock()
        defer { cachedApisLock.unlock() }

        if let existing = _cachedApis[server.identifier] {
            return existing
        } else {
            let api = HomeAssistantAPI(server: server, urlConfig: .default)
            _cachedApis[server.identifier] = api
            return api
        }
    }

    private var underlyingAPI: Promise<HomeAssistantAPI>?

    public var modelManager = LegacyModelManager()

    public var settingsStore = SettingsStore()

    // Keep this lazy so widget and Live Activity extension startup does not eagerly
    // create WebhookManager background URL sessions before they are actually needed.
    // The main app and extension background handlers still initialize it on first use.
    public lazy var webhooks = with(WebhookManager()) {
        // ^ because background url session identifiers cannot be reused, this must be a singleton-ish
        $0.register(responseHandler: WebhookResponseUpdateSensors.self, for: .updateSensors)
        $0.register(responseHandler: WebhookResponseLocation.self, for: .location)
        $0.register(responseHandler: WebhookResponseServiceCall.self, for: .serviceCall)
        $0.register(responseHandler: WebhookResponseUpdateComplications.self, for: .updateComplications)
    }

    public var sensors = with(SensorContainer()) {
        #if !os(macOS)
        // Core Motion has no activity classification on the Mac.
        $0.register(provider: ActivitySensor.self)
        #endif
        $0.register(provider: PedometerSensor.self)
        $0.register(provider: BatterySensor.self)
        $0.register(provider: StorageSensor.self)
        $0.register(provider: ConnectivitySensor.self)
        $0.register(provider: GeocoderSensor.self)
        $0.register(provider: InputOutputDeviceSensor.self)
        $0.register(provider: DisplaySensor.self)
        $0.register(provider: ActiveSensor.self)
        $0.register(provider: FrontmostAppSensor.self)
        $0.register(provider: FocusSensor.self)
        #if os(iOS) && !targetEnvironment(macCatalyst)
        // Focus Filters, and so the name of the running Focus, are an iOS feature.
        $0.register(provider: FocusNameSensor.self)
        #endif
        $0.register(provider: LastUpdateSensor.self)
        $0.register(provider: AppVersionSensor.self)
        $0.register(provider: LocationPermissionSensor.self)
        $0.register(provider: AudioOutputSensor.self)
        #if !os(macOS)
        // No Mac has a barometer.
        $0.register(provider: BarometerSensor.self)
        #endif
        $0.register(provider: KioskModeSensor.self)
        $0.register(provider: KioskBrightnessSensor.self)
        $0.register(provider: KioskVolumeSensor.self)
        $0.register(provider: KioskScreensaverSensor.self)
        $0.register(provider: CameraMotionSensor.self)
        $0.register(provider: CameraStreamSensor.self)
        #if os(iOS) && !targetEnvironment(macCatalyst)
        $0.register(provider: HingeSensor.self)
        $0.register(provider: DevicePoseSensor.self)
        $0.register(provider: HealthKitSensor.self)
        #endif
    }

    public var localized = LocalizedManager()

    public var tags: TagManager = EmptyTagManager()

    public var updater = Updater()
    public var serverAlerter = ServerAlerter()
    public var notificationAttachmentManager: NotificationAttachmentManager = NotificationAttachmentManagerImpl()

    /// Dispatchque local notifications (From the App to the App, not from Home Assistant)
    public var notificationDispatcher: LocalNotificationDispatcherProtocol = LocalNotificationDispatcher()

    public var forceCloseWarningManager = ForceCloseWarningManager()

    #if os(watchOS)
    public var backgroundRefreshScheduler = WatchBackgroundRefreshScheduler()
    #endif

    /// The watch's own `mobile_app` registrations, one per server. Compiled everywhere so the
    /// reporting built on it stays testable from the iOS unit-test target.
    public var watchDeviceRegistrations: WatchDeviceRegistrationStore = KeychainWatchDeviceRegistrationStore()

    #if os(macOS)
    /// The native app links the AppKit implementation directly.
    public var macBridge: MacBridge = MacBridgeImpl()
    #elseif targetEnvironment(macCatalyst)
    /// Mac Catalyst cannot link AppKit, so the implementation lives in a bundle loaded at runtime.
    public var macBridge: MacBridge = {
        guard let pluginUrl = Bundle(for: AppEnvironment.self).builtInPlugInsURL,
              let bundle = Bundle(url: pluginUrl.appendingPathComponent("MacBridge.bundle")) else {
            fatalError("couldn't load mac bridge bundle")
        }

        bundle.load()

        if let principalClass = bundle.principalClass as? MacBridge.Type {
            return principalClass.init()
        } else {
            fatalError("couldn't load mac bridge principal class")
        }
    }()
    #endif

    public lazy var activeState: ActiveStateManager = .init()

    public lazy var motionDetection: MotionDetectionManager = .init()

    public lazy var cameraStreamServer: CameraStreamServer = .init()

    public lazy var clientVersion: () -> Version = { AppConstants.clientVersion }

    public var onboardingObservation = OnboardingStateObservation()

    public lazy var kiosk = KioskModeManager()

    /// The latest hinge reading on a folding device, fed by the interaction the app attaches
    /// to its root view.
    public lazy var hinge = HingeObserver()

    public lazy var appLabs = AppLabsStore()

    /// The current kiosk mode configuration. Always available, defaulting to a disabled
    /// configuration when nothing has been persisted yet.
    public var kioskSettings: KioskSettings { kiosk.settings }

    public var isPerformingSingleShotLocationQuery = false

    public var backgroundTask: HomeAssistantBackgroundTaskRunner = AppEnvironment.processIsRunningTests
        ? ImmediateBackgroundTaskRunner()
        : ProcessInfoBackgroundTaskRunner()

    /// Use of 'appConfiguration' is preferred, but sometimes Beta builds are done as releases.
    public var isTestFlight = {
        #if DEBUG
        print("⚠️ isTestFlight returns TRUE while debugging")
        return true
        #else
        return AppEnvironment.isTestFlightReceipt()
        #endif
    }()

    /// On iOS a TestFlight build gets a `sandboxReceipt` file. On Mac Catalyst the receipt is always
    /// `_MASReceipt/receipt`, so the receipt type inside it (`ProductionSandbox` for TestFlight,
    /// `Production` for the App Store) is what tells them apart; the payload is signed, not encrypted.
    static func isTestFlightReceipt() -> Bool {
        guard let url = Bundle.main.appStoreReceiptURL else { return false }
        #if targetEnvironment(macCatalyst) || os(macOS)
        guard let receipt = try? Data(contentsOf: url),
              let marker = "ProductionSandbox".data(using: .utf8) else { return false }
        return receipt.range(of: marker) != nil
        #else
        return url.lastPathComponent == "sandboxReceipt"
        #endif
    }

    #if os(iOS) || os(macOS)
    public var isAppExtension = AppConstants.BundleID != Bundle.main.bundleIdentifier
    #elseif os(watchOS)
    public var isAppExtension = false
    #elseif os(macOS)
    public var isAppExtension = AppConstants.BundleID != Bundle.main.bundleIdentifier
    #endif
    public var isAppStore: Bool = {
        do {
            // https://developer.apple.com/library/archive/technotes/tn2259/_index.html suggested method
            if let url = Bundle.main.appStoreReceiptURL {
                // url is possibly provided but doesn't exist on disk
                _ = try Data(contentsOf: url)
                return true
            } else {
                return false
            }
        } catch {
            return false
        }
    }()

    /// Whether the app runs on a Mac, as the Catalyst app or as the native one.
    public var isMac: Bool = {
        #if targetEnvironment(macCatalyst) || os(macOS)
        return true
        #else
        return false
        #endif
    }()

    private let isFastlaneSnapshot = UserDefaults(suiteName: AppConstants.AppGroupID)!
        .bool(forKey: AppEnvironment.fastlaneSnapshotKey)

    static let fastlaneSnapshotKey = "FASTLANE_SNAPSHOT"
    /// The launch argument the end-to-end tests pass (`-E2E_SHARE_CONFIGURATION YES`) to have the app's
    /// extensions run in their configuration as well.
    static let e2eShareConfigurationKey = "E2E_SHARE_CONFIGURATION"

    /// An extension is not launched with the app's arguments, so it takes a build the end-to-end tests
    /// run for a debug one, and refreshes the server's token as a client the token was never issued to.
    /// When the tests ask, their configuration is stored in the app group, where an extension reads it.
    static func shareEndToEndConfiguration(from arguments: UserDefaults, in group: UserDefaults) {
        guard arguments.bool(forKey: fastlaneSnapshotKey), arguments.bool(forKey: e2eShareConfigurationKey) else {
            return
        }
        group.set(true, forKey: fastlaneSnapshotKey)
    }

    /// A client certificate the end-to-end tests hand to onboarding in place of the file picker,
    /// which a UI test cannot drive; only honored in their configuration.
    public var e2eClientCertificateFile: URL?

    /// This can be used to add debug statements.
    public var isDebug: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    public var isRunningTests: Bool {
        Self.processIsRunningTests
    }

    private static let processIsRunningTests = NSClassFromString("XCTest") != nil

    public var isBackgroundRequestsImmediate = {
        #if os(watchOS)
        true
        #else
        false
        #endif
    }

    public var appConfiguration: AppConfiguration {
        if isFastlaneSnapshot {
            return .fastlaneSnapshot
        } else if isDebug {
            return .debug
        } else {
            return .release
        }
    }

    public var Log: XCGLogger = AppEnvironment.makeLogger(runningTests: NSClassFromString("XCTest") != nil)

    /// A verbose console logger in tests; outside them, `makeAppLogger()`.
    static func makeLogger(runningTests: Bool) -> XCGLogger {
        if runningTests {
            let logger = XCGLogger()
            logger.outputLevel = .verbose
            return logger
        }
        return makeAppLogger()
    }

    /// The logger outside tests: the console in debug builds, plus a rotating file in the app group's
    /// logs directory.
    static func makeAppLogger() -> XCGLogger {
        // Create a logger object with no destinations
        let log = XCGLogger(identifier: "advancedLogger", includeDefaultDestinations: false)

        #if DEBUG
        log.dateFormatter = with(DateFormatter()) {
            $0.dateFormat = "HH:mm:ss.SSS"
            $0.locale = Locale.current
        }

        log.add(destination: with(ConsoleDestination()) {
            $0.outputLevel = .verbose
            $0.showLogIdentifier = false
            $0.showFunctionName = true
            $0.showThreadName = true
            $0.showLevel = true
            $0.showFileName = true
            $0.showLineNumber = true
            $0.showDate = true
        })
        #endif

        // Before the file is opened: what an earlier version wrote into it goes with it.
        LogRedactionUpgrade.removeEarlierDiagnostics(
            isEnabled: LogRedaction.isEnabled,
            defaults: UserDefaults(suiteName: AppConstants.AppGroupID),
            logsDirectory: AppConstants.LogsDirectory,
            clientEventsFile: AppConstants.clientEventsFile
        )

        let logPath = AppConstants.LogsDirectory.appendingPathComponent(
            ProcessInfo.processInfo.processName + ".txt",
            isDirectory: false
        )

        // Create a file log destination
        let isTestFlight = AppEnvironment.isTestFlightReceipt()
        let fileDestination = AutoRotatingFileDestination(
            writeToFile: logPath,
            identifier: "advancedLogger.fileDestination",
            shouldAppend: true,
            maxFileSize: 10_485_760,
            maxTimeInterval: 86400,
            // archived logs + 1 current, so realy this is -1'd
            targetMaxLogFiles: isTestFlight ? 8 : 4
        )

        // Optionally set some configuration options
        fileDestination.outputLevel = .verbose
        fileDestination.showLogIdentifier = false
        fileDestination.showFunctionName = true
        fileDestination.showThreadName = true
        fileDestination.showLevel = true
        fileDestination.showFileName = true
        fileDestination.showLineNumber = true
        fileDestination.showDate = true
        fileDestination.formatters = LogRedaction.isEnabled ? [LogRedactionFormatter()] : nil

        // Process this destination in the background
        fileDestination.logQueue = XCGLogger.logQueue

        // Add the destination to the logger
        log.add(destination: fileDestination)

        // Add basic app info, version info etc, to the start of the logs
        log.logAppDetails()

        return log
    }

    #if !os(macOS)
    /// Wrapper around CMMotionActivityManager
    public struct Motion {
        private let underlyingManager = CMMotionActivityManager()
        public var isAuthorized: () -> Bool = {
            guard !Current.isMac else { return false }
            return CMMotionActivityManager.authorizationStatus() == .authorized
        }

        public var isActivityAvailable: () -> Bool = {
            #if os(iOS) && targetEnvironment(simulator)
            return { true }
            #else
            return CMMotionActivityManager.isActivityAvailable
            #endif
        }()

        public lazy var queryStartEndOnQueueHandler: (
            Date, Date, OperationQueue, @escaping CMMotionActivityQueryHandler
        ) -> Void = { [underlyingManager] start, end, queue, handler in
            underlyingManager.queryActivityStarting(from: start, to: end, to: queue, withHandler: handler)
        }
    }

    public var motion = Motion()
    #endif

    /// Wrapper around CMPedometeer
    public struct Pedometer {
        private let underlyingPedometer = CMPedometer()
        public var isAuthorized: () -> Bool = {
            #if os(macOS)
            return false
            #else
            guard !Current.isMac else { return false }
            return CMPedometer.authorizationStatus() == .authorized
            #endif
        }

        public var isStepCountingAvailable: () -> Bool = CMPedometer.isStepCountingAvailable
        public lazy var queryStartEndHandler: (
            Date, Date, @escaping CMPedometerHandler
        ) -> Void = { [underlyingPedometer] start, end, handler in
            underlyingPedometer.queryPedometerData(from: start, to: end, withHandler: handler)
        }
    }

    public var pedometer = Pedometer()

    #if os(iOS) && !targetEnvironment(macCatalyst)
    public var healthKitService = HealthKitService()
    #endif

    #if !os(macOS)
    /// Wrapper around CMAltimeter for barometric pressure readings
    public struct Barometer {
        private let underlyingAltimeter = CMAltimeter()
        // isRelativeAltitudeAvailable checks for a barometer chip; the same hardware delivers
        // both relative altitude and barometric pressure via startRelativeAltitudeUpdates.
        public var isAvailable: () -> Bool = CMAltimeter.isRelativeAltitudeAvailable
        public var isAuthorized: () -> Bool = {
            guard !Current.isMac else { return false }
            return CMAltimeter.authorizationStatus() == .authorized
        }

        public lazy var startUpdatesOnQueueHandler: (
            OperationQueue, @escaping CMAltitudeHandler
        ) -> Void = { [underlyingAltimeter] queue, handler in
            underlyingAltimeter.startRelativeAltitudeUpdates(to: queue, withHandler: handler)
        }

        public lazy var stopUpdates: () -> Void = { [underlyingAltimeter] in
            underlyingAltimeter.stopRelativeAltitudeUpdates()
        }
    }

    public var barometer = Barometer()

    /// Multiplexes the single altimeter session `Barometer` exposes, so more than one consumer can
    /// read pressure at a time.
    public var barometerObserver = BarometerObserver()
    #endif

    public var device = DeviceWrapper()

    public var matter = MatterWrapper()

    /// Wrapper around CLGeocoder
    public struct Geocoder {
        public var geocode: (CLLocation) -> Promise<[CLPlacemark]> = CLGeocoder.geocode(location:)
    }

    public var geocoder = Geocoder()

    /// Wrapper around One Shot
    public struct Location {
        public lazy var oneShotLocation: (
            _ trigger: LocationUpdateTrigger,
            _ remaining: TimeInterval?
        ) -> Promise<CLLocation> = {
            CLLocationManager.oneShotLocation(timeout: $0.oneShotTimeout(maximum: $1))
        }

        /// `authorizationStatus` performs synchronous XPC to locationd and can block for
        /// seconds; avoid calling this on the main thread.
        public var permissionStatus: () -> CLAuthorizationStatus = {
            CLLocationManager.authorizationProbe.authorizationStatus
        }
    }

    public var location = Location()

    public var connectivity = ConnectivityWrapper()

    public var focusStatus = FocusStatusWrapper()

    public var focusFilter = FocusFilterWrapper()

    public var diskCache: DiskCache = DiskCacheImpl()

    public var bluetoothPermissionStatus: CBManagerAuthorization {
        CBCentralManager.authorization
    }

    public var userNotificationCenter: UNUserNotificationCenter {
        UNUserNotificationCenter.current()
    }

    #if !os(watchOS)
    /// Provides a way to handle Bonjour connections. Such as for scanning for Home Assistant instances.
    public var bonjour: () -> BonjourProtocol = {
        Bonjour()
    }

    /// Handles website data store for the app, such as cookies and local storage.
    public var websiteDataStoreHandler: WebsiteDataStoreHandlerProtocol = WebsiteDataStoreHandlerImpl.build()
    #endif

    /// Values stored for the given app session until terminated by the OS.
    public var appSessionValues: AppSessionValuesProtocol = AppSessionValues.shared

    public var locationManager: LocationManagerProtocol = LocationManager()
}
