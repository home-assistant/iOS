/// A button a `counter-actions` feature can show, by the name its `actions` option gives it:
/// the frontend's `COUNTER_ACTIONS`, in their order.
public enum CounterAction: String, CaseIterable, Sendable {
    case decrement
    case reset
    case increment
}
