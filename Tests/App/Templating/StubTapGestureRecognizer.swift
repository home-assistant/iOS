import UIKit

/// A tap that has already ended at a chosen point, for handlers that read the recognizer rather
/// than receive touches.
final class StubTapGestureRecognizer: UITapGestureRecognizer {
    private let point: CGPoint

    init(endedAt point: CGPoint) {
        self.point = point
        super.init(target: nil, action: nil)
    }

    override var state: UIGestureRecognizer.State {
        get { .ended }
        set {}
    }

    override func location(in view: UIView?) -> CGPoint {
        point
    }
}
