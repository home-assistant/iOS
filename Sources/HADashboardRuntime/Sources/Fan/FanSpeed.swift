/// One of the speeds a fan with a few of them can be set to: the frontend's `FanSpeed`.
///
/// A fan with two, three or four speeds (off among them) has names for them. One with more has
/// numbers.
public enum FanSpeed: Hashable {
    case off
    case on
    case low
    case medium
    case high
    case numbered(Int)

    /// What the speed is called in the frontend's own tables, which is also what tells the
    /// options of a control apart.
    public var id: String {
        switch self {
        case .off: "off"
        case .on: "on"
        case .low: "low"
        case .medium: "medium"
        case .high: "high"
        case let .numbered(number): String(number)
        }
    }

    public init?(id: String) {
        switch id {
        case FanSpeed.off.id: self = .off
        case FanSpeed.on.id: self = .on
        case FanSpeed.low.id: self = .low
        case FanSpeed.medium.id: self = .medium
        case FanSpeed.high.id: self = .high
        default:
            guard let number = Int(id) else {
                return nil
            }
            self = .numbered(number)
        }
    }
}
