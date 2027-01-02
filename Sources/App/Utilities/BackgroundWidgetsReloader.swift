import Foundation
import Shared
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Reloads the widgets when the user leaves the app, at most once per ``minimumInterval``.
///
/// Every reload has iOS draw each widget on the device again, so going in and out of the app a few
/// times in a row would redraw all of them each time. Reloads asked for elsewhere, by an action or a
/// notification command, don't go through here and are never held back.
final class BackgroundWidgetsReloader {
    static let minimumInterval: TimeInterval = 60

    /// A Mac app is never in the background: the user leaves it by going to another app.
    private static var leavingNotification: Notification.Name {
        #if os(macOS)
        AppLifecycle.willResignActiveNotification
        #else
        AppLifecycle.didEnterBackgroundNotification
        #endif
    }

    private let notificationCenter: NotificationCenter
    private let reload: () -> Void
    private(set) var lastReload: Date?

    init(
        notificationCenter: NotificationCenter = .default,
        reload: @escaping () -> Void = DataWidgetsUpdater.update
    ) {
        self.notificationCenter = notificationCenter
        self.reload = reload
    }

    func startObserving() {
        notificationCenter.addObserver(
            self,
            selector: #selector(appDidEnterBackground),
            name: Self.leavingNotification,
            object: nil
        )
    }

    @objc private func appDidEnterBackground() {
        let now = Current.date()
        if let lastReload {
            let elapsed = now.timeIntervalSince(lastReload)
            // A negative interval means the clock was set back, which must not hold reloads.
            guard elapsed < 0 || elapsed >= Self.minimumInterval else {
                Current.Log.verbose("Skipping widgets reload, the last one was \(Int(elapsed))s ago")
                return
            }
        }
        lastReload = now
        reload()
    }
}
