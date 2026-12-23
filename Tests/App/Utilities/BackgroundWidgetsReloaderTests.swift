import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit

@Suite(.isolatedEnvironment)
struct BackgroundWidgetsReloaderTests {
    /// Leaves the app at each of these seconds and returns the ones that reloaded the widgets.
    private func reloads(leavingAt seconds: [TimeInterval]) -> [TimeInterval] {
        var now: TimeInterval = 0
        var reloads: [TimeInterval] = []
        let center = NotificationCenter()
        let reloader = BackgroundWidgetsReloader(notificationCenter: center) { reloads.append(now) }
        reloader.startObserving()
        for second in seconds {
            now = second
            Current.date = { Date(timeIntervalSince1970: second) }
            center.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
        }
        return withExtendedLifetime(reloader) { reloads }
    }

    /// The minute counts from the last reload, not from the last exit: leaving the app every few
    /// seconds must not put the reload off forever.
    @Test func leavingRepeatedlyReloadsOncePerMinute() {
        #expect(reloads(leavingAt: [1000, 1010, 1059, 1060, 1100, 1121]) == [1000, 1060, 1121])
    }

    @Test func aClockSetBackDoesNotHoldReloads() {
        #expect(reloads(leavingAt: [1000, 400]) == [1000, 400])
    }

    /// The reloader the app uses, which asks WidgetKit for the reload.
    @Test func theAppsReloaderReloadsOnExit() {
        let now = Date(timeIntervalSince1970: 1000)
        Current.date = { now }
        let center = NotificationCenter()
        let reloader = BackgroundWidgetsReloader(notificationCenter: center)
        reloader.startObserving()
        #expect(reloader.lastReload == nil)

        center.post(name: UIApplication.didEnterBackgroundNotification, object: nil)
        #expect(reloader.lastReload == now)
    }
}
