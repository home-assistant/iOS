import Combine
import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit

@Suite(.sharedState)
@MainActor
struct KioskDisplaySleepControllerTests {
    @Test func catalystReleasesDisplaySleepActivityOnResignActiveAndScreenLock() async {
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = true
        defer { Current.isCatalyst = previousCatalyst }

        let center = NotificationCenter()
        let distributedCenter = NotificationCenter()
        var beginCalls: [ProcessInfo.ActivityOptions] = []
        var endCount = 0
        var idleTimerCalls: [Bool] = []

        let controller = KioskDisplaySleepController(
            beginActivity: { options, _ in
                beginCalls.append(options)
                return NSObject()
            },
            endActivity: { _ in
                endCount += 1
            },
            setIdleTimerDisabled: { idleTimerCalls.append($0) },
            notificationCenter: center,
            distributedNotificationCenter: distributedCenter,
            initialIsAppActive: true
        )

        controller.update(shouldKeepScreenOn: true)
        #expect(controller.isHoldingDisplaySleepActivity)
        #expect(beginCalls == [.idleDisplaySleepDisabled])
        #expect(idleTimerCalls.isEmpty)

        // Repeated updates while already active do not stack assertions.
        controller.update(shouldKeepScreenOn: true)
        #expect(beginCalls.count == 1)

        // Another app coming to the front releases the assertion.
        center.post(name: KioskDisplaySleepController.appDidResignActiveNotification, object: nil)
        await waitUntil { !controller.isHoldingDisplaySleepActivity }
        #expect(!controller.isHoldingDisplaySleepActivity)
        #expect(endCount == 1)

        // Subsequent update calls while inactive must not re-acquire the assertion.
        controller.update(shouldKeepScreenOn: true)
        #expect(!controller.isHoldingDisplaySleepActivity)
        #expect(beginCalls.count == 1)

        // Returning to frontmost re-acquires the assertion.
        center.post(name: KioskDisplaySleepController.appDidBecomeActiveNotification, object: nil)
        await waitUntil { controller.isHoldingDisplaySleepActivity }
        #expect(controller.isHoldingDisplaySleepActivity)
        #expect(beginCalls.count == 2)

        // Locking the Mac screen releases the assertion even while frontmost.
        distributedCenter.post(name: KioskDisplaySleepController.screenIsLockedNotification, object: nil)
        await waitUntil { !controller.isHoldingDisplaySleepActivity }
        #expect(!controller.isHoldingDisplaySleepActivity)
        #expect(endCount == 2)

        // Unlocking restores it while still frontmost and enabled.
        distributedCenter.post(name: KioskDisplaySleepController.screenIsUnlockedNotification, object: nil)
        await waitUntil { controller.isHoldingDisplaySleepActivity }
        #expect(controller.isHoldingDisplaySleepActivity)
        #expect(beginCalls.count == 3)

        // Turning off keep-screen-on releases the assertion immediately.
        controller.update(shouldKeepScreenOn: false)
        #expect(!controller.isHoldingDisplaySleepActivity)
        #expect(endCount == 3)
    }

    @Test func iOSUsesIdleTimerDisabledWithoutDisplaySleepActivity() {
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = false
        defer { Current.isCatalyst = previousCatalyst }

        var beginCount = 0
        var idleTimerCalls: [Bool] = []

        let controller = KioskDisplaySleepController(
            beginActivity: { _, _ in
                beginCount += 1
                return NSObject()
            },
            endActivity: { _ in },
            setIdleTimerDisabled: { idleTimerCalls.append($0) },
            notificationCenter: NotificationCenter(),
            distributedNotificationCenter: NotificationCenter(),
            initialIsAppActive: true
        )

        controller.update(shouldKeepScreenOn: true)
        controller.update(shouldKeepScreenOn: false)

        #expect(beginCount == 0)
        #expect(!controller.isHoldingDisplaySleepActivity)
        #expect(idleTimerCalls == [true, false])
    }

    @Test func catalystObservesKioskSettingsPublisherWithoutDashboardCallbacks() async {
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = true
        defer { Current.isCatalyst = previousCatalyst }

        let center = NotificationCenter()
        let subject = CurrentValueSubject<KioskSettings, Never>(
            KioskSettings(enabled: true, keepScreenOn: true)
        )
        var beginCount = 0
        var endCount = 0

        let controller = KioskDisplaySleepController(
            beginActivity: { _, _ in
                beginCount += 1
                return NSObject()
            },
            endActivity: { _ in
                endCount += 1
            },
            setIdleTimerDisabled: { _ in },
            notificationCenter: center,
            distributedNotificationCenter: NotificationCenter(),
            initialIsAppActive: true,
            kioskSettingsPublisher: subject.eraseToAnyPublisher()
        )

        await waitUntil { controller.isHoldingDisplaySleepActivity }
        #expect(controller.isHoldingDisplaySleepActivity)
        #expect(beginCount == 1)

        // Disabling Keep screen on from a standalone Settings window after all dashboard windows close
        // must release the assertion and keep it released across subsequent activation notifications.
        subject.send(KioskSettings(enabled: true, keepScreenOn: false))
        await waitUntil { !controller.isHoldingDisplaySleepActivity }
        #expect(!controller.isHoldingDisplaySleepActivity)
        #expect(endCount == 1)

        center.post(name: KioskDisplaySleepController.appDidBecomeActiveNotification, object: nil)
        await LoadTolerantDeadline.mainQueueTurn()
        #expect(!controller.isHoldingDisplaySleepActivity)
        #expect(beginCount == 1)
    }

    @Test func catalystDefaultActivityClosuresAcquireAndReleaseOnPlatformSwitch() {
        let previousCatalyst = Current.isCatalyst
        let previousIdleTimer = UIApplication.shared.isIdleTimerDisabled
        Current.isCatalyst = true
        defer {
            Current.isCatalyst = previousCatalyst
            UIApplication.shared.isIdleTimerDisabled = previousIdleTimer
        }

        let controller = KioskDisplaySleepController(
            notificationCenter: NotificationCenter(),
            distributedNotificationCenter: NotificationCenter(),
            initialIsAppActive: true
        )

        controller.update(shouldKeepScreenOn: true)
        #expect(controller.isHoldingDisplaySleepActivity)

        // Switching to the non-Catalyst branch while an activity is held releases it cleanly.
        Current.isCatalyst = false
        controller.update(shouldKeepScreenOn: false)
        #expect(!controller.isHoldingDisplaySleepActivity)
        #expect(!UIApplication.shared.isIdleTimerDisabled)
    }

    private func waitUntil(condition: @escaping @MainActor () -> Bool) async {
        _ = await LoadTolerantDeadline.waitUntil(condition)
    }
}
