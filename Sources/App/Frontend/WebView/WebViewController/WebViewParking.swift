import UIKit
import WebKit

/// Takes a web view out of its window, which hides its page, while nobody can see that window.
@MainActor
final class WebViewParking {
    typealias TimerScheduler = @MainActor (TimeInterval, @escaping @MainActor () -> Void) -> () -> Void

    /// Long enough that a quick switch to another app and back parks nothing.
    static let defaultDelay: TimeInterval = 30

    private let delay: TimeInterval
    private let scheduleTimer: TimerScheduler

    private(set) var isParked: Bool = false
    private var cancelTimer: (() -> Void)?
    private var index: Int = 0
    private var hadFirstResponder: Bool = false

    init(
        delay: TimeInterval = WebViewParking.defaultDelay,
        scheduleTimer: @escaping TimerScheduler = WebViewParking.defaultScheduleTimer
    ) {
        self.delay = delay
        self.scheduleTimer = scheduleTimer
    }

    /// Runs `action` after the delay unless cancelled, one at a time and never while parked.
    func schedule(_ action: @escaping @MainActor () -> Void) {
        guard !isParked, cancelTimer == nil else { return }
        cancelTimer = scheduleTimer(delay) { [weak self] in
            guard let self else { return }
            cancelTimer = nil
            action()
        }
    }

    func cancelScheduled() {
        cancelTimer?()
        cancelTimer = nil
    }

    /// Takes `webView` out of its superview.
    /// - Returns: Whether this call took the web view out. One that is in no view cannot be parked.
    @discardableResult
    func park(_ webView: WKWebView) -> Bool {
        guard !isParked, let container = webView.superview else { return false }
        isParked = true
        index = container.subviews.firstIndex(of: webView) ?? 0
        // Leaving the window costs the web view the keyboard, and nothing gives it back on its own.
        hadFirstResponder = webView.containsFirstResponder
        webView.removeFromSuperview()
        return true
    }

    /// Puts `webView` back where it was. Its constraints to its siblings are the caller's to restore.
    /// - Returns: Whether this call put the web view back.
    @discardableResult
    func unpark(_ webView: WKWebView, into container: UIView) -> Bool {
        guard isParked else { return false }
        isParked = false
        container.insertSubview(webView, at: min(index, container.subviews.count))
        if hadFirstResponder {
            webView.becomeFirstResponder()
        }
        return true
    }

    private static func defaultScheduleTimer(
        delay: TimeInterval,
        action: @escaping @MainActor () -> Void
    ) -> () -> Void {
        // On the main run loop, so the action runs as the timer fires: one that is queued instead could
        // still run after its timer was cancelled.
        let timer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { _ in
            MainActor.assumeIsolated {
                action()
            }
        }
        return {
            timer.invalidate()
        }
    }
}

private extension UIView {
    var containsFirstResponder: Bool {
        isFirstResponder || subviews.contains { $0.containsFirstResponder }
    }
}
