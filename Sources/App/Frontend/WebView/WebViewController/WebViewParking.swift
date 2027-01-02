#if os(macOS)
import AppKit
#else
import UIKit
#endif
import Shared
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

    /// Takes `webView` out of its superview and returns whether it did.
    @discardableResult
    func park(_ webView: WKWebView) -> Bool {
        guard !isParked, let container = webView.superview else { return false }
        isParked = true
        index = container.subviews.firstIndex(of: webView) ?? 0
        // Leaving the window costs the web view the keyboard, and nothing gives it back on its own.
        #if os(macOS)
        hadFirstResponder = (webView.window?.firstResponder as? NSView)?.isDescendant(of: webView) ?? false
        #else
        hadFirstResponder = webView.containsFirstResponder
        #endif
        webView.removeFromSuperview()
        return true
    }

    /// Puts `webView` back where it was and returns whether it did. Constraints are the caller's to restore.
    @discardableResult
    func unpark(_ webView: WKWebView, into container: PlatformView) -> Bool {
        guard isParked else { return false }
        isParked = false
        #if os(macOS)
        let above = index > 0 && index <= container.subviews.count ? container.subviews[index - 1] : nil
        container.addSubview(webView, positioned: above == nil ? .below : .above, relativeTo: above)
        if hadFirstResponder {
            webView.window?.makeFirstResponder(webView)
        }
        #else
        container.insertSubview(webView, at: min(index, container.subviews.count))
        if hadFirstResponder {
            webView.becomeFirstResponder()
        }
        #endif
        return true
    }

    private static func defaultScheduleTimer(
        delay: TimeInterval,
        action: @escaping @MainActor () -> Void
    ) -> () -> Void {
        // A main run loop timer runs the action as it fires, so a cancelled one never runs it.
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

#if !os(macOS)
private extension UIView {
    var containsFirstResponder: Bool {
        isFirstResponder || subviews.contains { $0.containsFirstResponder }
    }
}
#endif
