#if os(macOS)
import AppKit
#else
import UIKit
#endif

#if os(macOS)
/// Wakes the screensaver on a key press, a click, or the pointer moving further than a nudge of the desk.
final class MacInputWakeView: NSView {
    private static let wakeDistanceThreshold: CGFloat = 12
    var onWake: (() -> Void)?
    private var initialPointerLocation: CGPoint?

    override var acceptsFirstResponder: Bool { true }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard window != nil else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            window?.makeFirstResponder(self)
        }
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(
            rect: .zero,
            options: [.mouseMoved, .mouseEnteredAndExited, .activeInKeyWindow, .inVisibleRect],
            owner: self
        ))
    }

    override func keyDown(with event: NSEvent) {
        onWake?()
    }

    override func mouseDown(with event: NSEvent) {
        onWake?()
    }

    override func mouseMoved(with event: NSEvent) {
        pointerMoved(to: convert(event.locationInWindow, from: nil))
    }

    override func mouseExited(with event: NSEvent) {
        initialPointerLocation = nil
    }

    func pointerMoved(to point: CGPoint) {
        guard let anchor = initialPointerLocation else {
            initialPointerLocation = point
            return
        }
        if hypot(point.x - anchor.x, point.y - anchor.y) >= Self.wakeDistanceThreshold {
            initialPointerLocation = point
            onWake?()
        }
    }
}
#else
final class MacInputWakeView: UIView {
    private static let wakeDistanceThreshold: CGFloat = 12
    var onWake: (() -> Void)?
    private var initialHoverPoint: CGPoint?

    override var canBecomeFirstResponder: Bool { true }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        let hover = UIHoverGestureRecognizer(target: self, action: #selector(handleHover(_:)))
        addGestureRecognizer(hover)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self, window != nil else { return }
            becomeFirstResponder()
        }
    }

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        onWake?()
    }

    @objc func handleHover(_ recognizer: UIHoverGestureRecognizer) {
        let point = recognizer.location(in: self)
        switch recognizer.state {
        case .began:
            initialHoverPoint = point
        case .changed:
            guard let anchor = initialHoverPoint else {
                initialHoverPoint = point
                return
            }
            if hypot(point.x - anchor.x, point.y - anchor.y) >= Self.wakeDistanceThreshold {
                initialHoverPoint = point
                onWake?()
            }
        default:
            initialHoverPoint = nil
        }
    }
}
#endif
