/// A button a `vacuum-commands` feature can show, by the name its `commands` option gives it:
/// the frontend's `VacuumCommand`.
public enum VacuumCommand: String, CaseIterable, Sendable {
    case startPause = "start_pause"
    case stop
    case cleanSpot = "clean_spot"
    case locate
    case returnHome = "return_home"

    /// The row when the feature names none.
    public static let defaults: [VacuumCommand] = [.startPause, .stop, .returnHome]

    /// The vacuum's features that make the button worth showing: any one of them is enough.
    var features: [VacuumFeature] {
        switch self {
        case .startPause: [.pause, .start]
        case .stop: [.stop]
        case .cleanSpot: [.cleanSpot]
        case .locate: [.locate]
        case .returnHome: [.returnHome]
        }
    }
}
