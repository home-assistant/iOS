import UIKit
import UIKit.UIGestureRecognizerSubclass

/// A pinch recognizer whose state, scale, view and touch location are set by the test.
final class ScriptedPinchGestureRecognizer: UIPinchGestureRecognizer {
    var scriptedState: UIGestureRecognizer.State = .possible
    var scriptedScale: CGFloat = 1
    private let scriptedLocation: CGPoint
    private weak var scriptedView: UIView?

    init(location: CGPoint, view: UIView?) {
        self.scriptedLocation = location
        self.scriptedView = view
        super.init(target: nil, action: nil)
    }

    override var state: UIGestureRecognizer.State {
        get { scriptedState }
        set { scriptedState = newValue }
    }

    override var scale: CGFloat {
        get { scriptedScale }
        set { scriptedScale = newValue }
    }

    override var view: UIView? {
        scriptedView
    }

    override func location(in view: UIView?) -> CGPoint {
        scriptedLocation
    }
}
