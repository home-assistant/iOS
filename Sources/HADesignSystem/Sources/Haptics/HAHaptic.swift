/// A touch the user can feel in answer to something they did to a control.
///
/// Frontend counterpart: the `haptic` event the frontend fires through `forwardHaptic`, which
/// only ever asks for a light tap. The kinds here are what a native control needs beyond that:
/// a slider that ticks as it is dragged and says when it reaches an end.
public enum HAHaptic: String, CaseIterable, Sendable {
    /// A button did what it does.
    case tap
    /// A switch changed position.
    case toggle
    /// A slider moved a step, or another option was picked.
    case step
    /// A slider reached one of its ends.
    case limit
    /// What was asked for worked, when that is worth saying.
    case success
    /// What was asked for did not work.
    case failure
    /// A question stands between a tap and what it does.
    case warning
}
