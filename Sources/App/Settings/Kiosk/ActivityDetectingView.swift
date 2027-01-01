#if !os(macOS)
import Shared
import UIKit

final class ActivityDetectingView: UIView, UIGestureRecognizerDelegate {
    private static let hoverActivityThreshold: CGFloat = 4
    var onActivity: (() -> Void)?
    private weak var hoverRecognizer: UIHoverGestureRecognizer?
    private weak var scrollRecognizer: UIPanGestureRecognizer?
    private weak var recognizer: AnyTouchRecognizer?
    private var lastHoverPoint: CGPoint?
    #if targetEnvironment(macCatalyst)
    private nonisolated(unsafe) var keyDownMonitor: AnyObject?
    #endif

    deinit {
        #if targetEnvironment(macCatalyst)
        if let keyDownMonitor {
            Current.macBridge.removeEventMonitor(keyDownMonitor)
        }
        #endif
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()

        if let hoverRecognizer {
            hoverRecognizer.view?.removeGestureRecognizer(hoverRecognizer)
            self.hoverRecognizer = nil
            lastHoverPoint = nil
        }
        if let scrollRecognizer {
            scrollRecognizer.view?.removeGestureRecognizer(scrollRecognizer)
            self.scrollRecognizer = nil
        }
        if let recognizer {
            recognizer.view?.removeGestureRecognizer(recognizer)
            self.recognizer = nil
        }
        #if targetEnvironment(macCatalyst)
        if let keyDownMonitor {
            Current.macBridge.removeEventMonitor(keyDownMonitor)
            self.keyDownMonitor = nil
        }
        #endif

        guard let window else { return }
        if Current.isMac {
            let hover = UIHoverGestureRecognizer(target: self, action: #selector(handleHover(_:)))
            hover.cancelsTouchesInView = false
            hover.delegate = self
            window.addGestureRecognizer(hover)
            hoverRecognizer = hover

            let scroll = UIPanGestureRecognizer(target: self, action: #selector(handleScroll(_:)))
            scroll.allowedScrollTypesMask = .all
            scroll.allowedTouchTypes = []
            scroll.cancelsTouchesInView = false
            scroll.delaysTouchesBegan = false
            scroll.delaysTouchesEnded = false
            scroll.delegate = self
            window.addGestureRecognizer(scroll)
            scrollRecognizer = scroll

            #if targetEnvironment(macCatalyst)
            keyDownMonitor = Current.macBridge.addLocalKeyDownMonitor { [weak self] in
                guard let self, self.window?.isKeyWindow == true else { return }
                onActivity?()
            }
            #endif
        }
        let recognizer = AnyTouchRecognizer()
        recognizer.onTouch = { [weak self] in self?.onActivity?() }
        recognizer.cancelsTouchesInView = false
        recognizer.delaysTouchesBegan = false
        recognizer.delaysTouchesEnded = false
        recognizer.delegate = self
        window.addGestureRecognizer(recognizer)
        self.recognizer = recognizer
    }

    @objc func handleScroll(_ recognizer: UIPanGestureRecognizer) {
        if recognizer.state == .began || recognizer.state == .changed {
            onActivity?()
        }
    }

    @objc func handleHover(_ recognizer: UIHoverGestureRecognizer) {
        guard let window else { return }
        let point = recognizer.location(in: window)
        switch recognizer.state {
        case .began:
            lastHoverPoint = point
        case .changed:
            guard let previous = lastHoverPoint else {
                lastHoverPoint = point
                return
            }
            if hypot(point.x - previous.x, point.y - previous.y) >= Self.hoverActivityThreshold {
                lastHoverPoint = point
                onActivity?()
            }
        default:
            lastHoverPoint = nil
        }
    }

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
    ) -> Bool {
        true
    }

    private final class AnyTouchRecognizer: UIGestureRecognizer {
        var onTouch: (() -> Void)?

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
            super.touchesBegan(touches, with: event)
            onTouch?()
        }

        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
            super.touchesMoved(touches, with: event)
            onTouch?()
        }
    }
}
#endif
