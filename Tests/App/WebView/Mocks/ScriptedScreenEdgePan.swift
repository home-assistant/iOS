import UIKit

/// A screen-edge pan whose state is whatever the test says, since a real one only changes state while
/// touches are being delivered.
final class ScriptedScreenEdgePan: UIScreenEdgePanGestureRecognizer {
    var scriptedState: UIGestureRecognizer.State = .possible

    override var state: UIGestureRecognizer.State {
        get { scriptedState }
        set { scriptedState = newValue }
    }
}
