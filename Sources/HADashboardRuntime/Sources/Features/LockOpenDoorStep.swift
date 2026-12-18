/// Where the button of a `lock-open-door` feature is: the frontend's `ButtonState` in
/// `hui-lock-open-door-card-feature`.
///
/// A tap asks to be sure; a second within five seconds opens the door, and the feature says so
/// for two. Either goes back to the start on its own.
public enum LockOpenDoorStep: String, CaseIterable, Sendable {
    case normal
    case confirm
    case done

    /// Where a tap on the button leads, and whether it opens the door.
    public var afterTap: (step: LockOpenDoorStep, opens: Bool) {
        switch self {
        case .normal, .done: (.confirm, false)
        case .confirm: (.done, true)
        }
    }

    /// How long the step lasts before the button is back to normal. `nil` for the normal one.
    public var timeout: Duration? {
        switch self {
        case .normal: nil
        case .confirm: .seconds(5)
        case .done: .seconds(2)
        }
    }
}
