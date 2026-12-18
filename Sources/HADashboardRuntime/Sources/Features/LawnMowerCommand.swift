/// A button a `lawn-mower-commands` feature can show, by the name its `commands` option gives
/// it: the frontend's `LawnMowerCommand`.
public enum LawnMowerCommand: String, CaseIterable, Sendable {
    case startPause = "start_pause"
    case dock

    /// The mower's features that make the button worth showing: any one of them is enough.
    var features: [LawnMowerFeature] {
        switch self {
        case .startPause: [.pause, .startMowing]
        case .dock: [.dock]
        }
    }
}
