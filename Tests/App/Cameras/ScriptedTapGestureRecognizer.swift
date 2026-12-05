import UIKit
import UIKit.UIGestureRecognizerSubclass

/// A tap recognizer whose state, view and touch location are set by the test.
final class ScriptedTapGestureRecognizer: UITapGestureRecognizer {
    var scriptedState: UIGestureRecognizer.State = .possible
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

    override var view: UIView? {
        scriptedView
    }

    override func location(in view: UIView?) -> CGPoint {
        scriptedLocation
    }
}
