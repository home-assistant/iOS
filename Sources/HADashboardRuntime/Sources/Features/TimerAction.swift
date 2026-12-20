/// A button a `timer-actions` feature can show, by the name its `actions` option gives it: the
/// frontend's `TIMER_ACTIONS`, in their order.
public enum TimerAction: String, CaseIterable, Sendable {
    case start
    case pause
    case cancel
    case finish

    /// The row when the feature names none: the frontend's `DEFAULT_TIMER_ACTIONS`.
    public static let defaults: [TimerAction] = [.start, .pause, .cancel]
}
