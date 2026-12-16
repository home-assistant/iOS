import UIKit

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
