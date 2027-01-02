import Foundation
import PromiseKit
import Shared
#if os(macOS)
import AppKit
#else
import UIKit
#endif

class LifecycleManager {
    private let periodicUpdateManager = PeriodicUpdateManager(
        applicationStateGetter: { ApplicationState.current }
    )
    private let widgetsReloader = BackgroundWidgetsReloader()
    private var underlyingActive: UInt32 = 0
    private(set) var isActive: Bool {
        get {
            OSAtomicOr32(0, &underlyingActive) != 0
        }
        set {
            if newValue {
                OSAtomicTestAndSet(0, &underlyingActive)
            } else {
                OSAtomicTestAndClear(0, &underlyingActive)
            }
        }
    }

    init() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(didBecomeActive),
            name: AppLifecycle.didBecomeActiveNotification,
            object: nil
        )
        if Current.isMac {
            // on macOS, background/foreground is less of a concept
            // on catalina, the app will 'background' and 'foreground' when hidden
            // on big sur and beyond, the background/foreground lifecycle never seems to happen
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(warmConnect),
                name: .init(rawValue: "NSApplicationDidBecomeActiveNotification"),
                object: nil
            )
        } else {
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(warmConnect),
                name: AppLifecycle.willEnterForegroundNotification,
                object: nil
            )
        }
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(willEnterForeground),
            name: AppLifecycle.willEnterForegroundNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(didEnterBackground),
            name: AppLifecycle.didEnterBackgroundNotification,
            object: nil
        )
        widgetsReloader.startObserving()
        #if os(macOS)
        // A Mac app has no foreground transition to mark it active, so it is from the moment it launches.
        self.isActive = true
        #endif
    }

    func didFinishLaunching() {
        // A background launch (location event, WatchConnectivity wake, background URLSession, …)
        // never passes through didEnterBackground, so suspension would stay unarmed and any
        // database access could be caught holding the app-group SQLite file lock when the process
        // freezes (0xdead10cc). Catalyst is excluded like the rest of its lifecycle handling: it can
        // report .background at launch without a foreground transition ever following to resume.
        if !Current.isMac, ApplicationState.current == .background {
            AppDatabaseSuspension.suspendIfIdle()
        }
        Current.backgroundTask(withName: BackgroundTask.lifecycleManagerDidFinishLaunching.rawValue) { _ in
            when(fulfilled: Current.apis.map { api in
                api.CreateEvent(
                    eventType: "ios.finished_launching",
                    eventData: api.sharedEventDeviceInfo
                )
            })
        }.cauterize()

        // The voice tools listener is bound here rather than lazily on first use: Home Assistant
        // connects to it whenever it likes, so it has to be up before anything asks for it. A
        // background launch is skipped — the settings it reads live in the database that was just
        // suspended above, and the first foreground starts it anyway.
        if Current.isMac || ApplicationState.current != .background {
            Task { @MainActor in
                WyomingServerController.shared.applyConfiguration()
            }
        }

        // Resolve the network info (SSID) before the first connect so we don't pick the remote URL while on
        // the home network and get rejected.
        Task { @MainActor [periodicUpdateManager] in
            await Current.connectivity.refreshNetworkInformation()
            periodicUpdateManager.connectAPI(reason: .cold)
        }
    }

    @objc private func willEnterForeground() {
        isActive = true
        Task { @MainActor in
            WyomingServerController.shared.applicationWillEnterForeground()
        }
        AppDatabaseSuspension.resume()
        refreshNetworkInformation()
        syncLiveActivities()
    }

    /// Reconcile running Live Activities with Core on every foreground, releasing tokens for any
    /// that ended while the app was backgrounded so Core stops pushing to them.
    private func syncLiveActivities() {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        if #available(iOS 17.2, macOS 14.2, *) {
            Task { await Current.liveActivityRegistry?.reattach() }
        }
        #endif
    }

    @objc private func didEnterBackground() {
        isActive = false
        Task { @MainActor in
            WyomingServerController.shared.applicationDidEnterBackground()
        }
        needsAppOpenLocationUpdate = true
        AppDatabaseSuspension.suspendIfIdle()
        Current.backgroundTask(withName: BackgroundTask.lifecycleManagerDidEnterBackground.rawValue) { _ in
            when(fulfilled: Current.apis.map { api in
                api.CreateEvent(
                    eventType: "ios.entered_background",
                    eventData: api.sharedEventDeviceInfo
                )
            })
        }.cauterize()

        periodicUpdateManager.invalidatePeriodicUpdateTimer(forBackground: true)
        BackgroundRefreshManager.scheduleAppRefresh()
    }

    private var hasTriggeredWarm = false

    @objc private func warmConnect() {
        if hasTriggeredWarm {
            // iOS 13+ scene API triggers foreground on initial launch, too, so we ignore it
            periodicUpdateManager.connectAPI(reason: .warm)
        }
        hasTriggeredWarm = true
    }

    @objc private func didBecomeActive() {
        Current.backgroundTask(withName: BackgroundTask.lifecycleManagerDidBecomeActive.rawValue) { _ in
            when(fulfilled: Current.apis.map { api in
                api.CreateEvent(
                    eventType: "ios.became_active",
                    eventData: api.sharedEventDeviceInfo
                )
            })
        }.cauterize()
        refreshNetworkInformation()
        sendLocationUpdateForAppOpenIfNeeded()
    }

    /// Tracks whether the next `didBecomeActive` counts as opening the app (cold launch or return from
    /// the background). Reactivations inside a foreground session — dismissing a system alert or the
    /// app switcher — don't pass through `didEnterBackground`, so they don't re-arm this.
    private var needsAppOpenLocationUpdate = true

    private func sendLocationUpdateForAppOpenIfNeeded() {
        guard needsAppOpenLocationUpdate else { return }
        needsAppOpenLocationUpdate = false

        // Collecting every sensor takes the main thread for a moment. On a cold launch that moment
        // is the launch screen fading into the first screen, which it made stutter: the update
        // waits for the fade. Coming back from the background there is no launch screen to wait for.
        MainActor.assumeIsolated {
            LaunchSplashOverlayState.shared.afterHandOff(timeout: Self.appOpenUpdateWait) { [weak self] in
                self?.sendLocationUpdateForAppOpen()
            }
        }
    }

    /// How long the update on opening the app waits for the launch screen at most.
    private static let appOpenUpdateWait: Duration = .seconds(3)

    private func sendLocationUpdateForAppOpen() {
        HomeAssistantAPI.manuallyUpdate(
            applicationState: ApplicationState.current,
            type: .appOpened
        ).catch { error in
            Current.Log.error("failed to update location on app open: \(error)")
        }
    }

    private func refreshNetworkInformation() {
        Task {
            await Current.connectivity.refreshNetworkInformation()
        }
    }
}
