import Combine
import Foundation
import Shared
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Prevents display sleep while kiosk mode's "Keep screen on" is enabled.
///
/// On iOS, `UIApplication.isIdleTimerDisabled` keeps the screen awake while the app is active.
/// On a Mac there is no such property, or it is a no-op under Catalyst, so we hold a `ProcessInfo`
/// `.idleDisplaySleepDisabled`
/// activity while the app is frontmost and unlocked, releasing it as soon as another app activates,
/// the Mac screen locks, or kiosk mode stops requesting it.
@MainActor
final class KioskDisplaySleepController {
    static let shared = KioskDisplaySleepController(
        kioskSettingsPublisher: Current.kiosk.settingsPublisher
    )

    static let appDidBecomeActiveNotification = Notification.Name("NSApplicationDidBecomeActiveNotification")
    static let appDidResignActiveNotification = Notification.Name("NSApplicationDidResignActiveNotification")
    static let screenIsLockedNotification = Notification.Name("com.apple.screenIsLocked")
    static let screenIsUnlockedNotification = Notification.Name("com.apple.screenIsUnlocked")

    private let beginActivity: (ProcessInfo.ActivityOptions, String) -> NSObjectProtocol
    private let endActivity: (NSObjectProtocol) -> Void
    private let setIdleTimerDisabled: (Bool) -> Void

    private var displaySleepActivity: NSObjectProtocol?
    private var shouldKeepScreenOn = false
    private var isAppActive: Bool
    private var isScreenLocked = false
    private var cancellables = Set<AnyCancellable>()

    init(
        beginActivity: @escaping (ProcessInfo.ActivityOptions, String) -> NSObjectProtocol = {
            ProcessInfo.processInfo.beginActivity(options: $0, reason: $1)
        },
        endActivity: @escaping (NSObjectProtocol) -> Void = {
            ProcessInfo.processInfo.endActivity($0)
        },
        setIdleTimerDisabled: @escaping (Bool) -> Void = {
            #if os(macOS)
            _ = $0
            #else
            UIApplication.shared.isIdleTimerDisabled = $0
            #endif
        },
        notificationCenter: NotificationCenter = .default,
        distributedNotificationCenter: NotificationCenter? = nil,
        initialIsAppActive: Bool? = nil,
        kioskSettingsPublisher: AnyPublisher<KioskSettings, Never>? = nil
    ) {
        self.beginActivity = beginActivity
        self.endActivity = endActivity
        self.setIdleTimerDisabled = setIdleTimerDisabled
        self.isAppActive = initialIsAppActive ?? Self.resolveInitialIsAppActive()

        let resolvedDistributedCenter = distributedNotificationCenter ?? Self.defaultDistributedNotificationCenter()

        notificationCenter.publisher(for: Self.appDidBecomeActiveNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isAppActive = true
                self?.apply()
            }
            .store(in: &cancellables)

        notificationCenter.publisher(for: Self.appDidResignActiveNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isAppActive = false
                self?.apply()
            }
            .store(in: &cancellables)

        if let resolvedDistributedCenter {
            resolvedDistributedCenter.publisher(for: Self.screenIsLockedNotification)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] _ in
                    self?.isScreenLocked = true
                    self?.apply()
                }
                .store(in: &cancellables)

            resolvedDistributedCenter.publisher(for: Self.screenIsUnlockedNotification)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] _ in
                    self?.isScreenLocked = false
                    self?.apply()
                }
                .store(in: &cancellables)
        }

        // Observe kiosk settings directly so disabling Kiosk Mode or Keep screen on from a
        // standalone Settings window still releases the assertion after all dashboard windows close.
        if let kioskSettingsPublisher {
            kioskSettingsPublisher
                .map { $0.enabled && $0.keepScreenOn }
                .removeDuplicates()
                .receive(on: DispatchQueue.main)
                .sink { [weak self] shouldKeepScreenOn in
                    self?.update(shouldKeepScreenOn: shouldKeepScreenOn)
                }
                .store(in: &cancellables)
        }
    }

    var isHoldingDisplaySleepActivity: Bool {
        displaySleepActivity != nil
    }

    func update(shouldKeepScreenOn: Bool) {
        self.shouldKeepScreenOn = shouldKeepScreenOn
        apply()
    }

    private func apply() {
        if Current.isMac {
            let shouldHoldActivity = shouldKeepScreenOn && isAppActive && !isScreenLocked
            if shouldHoldActivity {
                if displaySleepActivity == nil {
                    displaySleepActivity = beginActivity(
                        .idleDisplaySleepDisabled,
                        "Home Assistant Kiosk Mode keep screen on"
                    )
                }
            } else if let activity = displaySleepActivity {
                endActivity(activity)
                displaySleepActivity = nil
            }
        } else {
            if let activity = displaySleepActivity {
                endActivity(activity)
                displaySleepActivity = nil
            }
            setIdleTimerDisabled(shouldKeepScreenOn)
        }
    }

    private static func resolveInitialIsAppActive() -> Bool {
        #if os(macOS)
        return NSApplication.shared.isActive
        #elseif targetEnvironment(macCatalyst)
        if let frontmostBundleID = Current.macBridge.frontmostApplication?.bundleIdentifier,
           let ownBundleID = Bundle.main.bundleIdentifier {
            return frontmostBundleID == ownBundleID
        }
        return true
        #else
        return UIApplication.shared.applicationState == .active
        #endif
    }

    private static func defaultDistributedNotificationCenter() -> NotificationCenter? {
        #if targetEnvironment(macCatalyst) || os(macOS)
        return Current.macBridge.distributedNotificationCenter
        #else
        return nil
        #endif
    }
}
