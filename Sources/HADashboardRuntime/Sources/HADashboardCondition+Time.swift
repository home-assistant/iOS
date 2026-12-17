import Foundation

public extension [HADashboardCondition] {
    /// Whether any of the conditions, at any depth, is about the time of day, and so can start or
    /// stop holding with no state changing.
    var dependOnTime: Bool {
        contains { condition in
            switch condition {
            case .time: true
            case let .and(conditions), let .or(conditions), let .not(conditions): conditions.dependOnTime
            default: false
            }
        }
    }
}
