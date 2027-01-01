import Foundation

/// The ways a repeat action repeats, by the key of its options that says which.
enum AutomationRepeatType: String, CaseIterable {
    case count
    case `while`
    case until
    case forEach = "for_each"

    /// The one a repeat action's options were written with; a number of times when none is.
    init(options: HADashboardValue) {
        let written = options.objectValue ?? [:]
        self = Self.allCases.first { written[$0.rawValue] != nil } ?? .count
    }

    /// What the frontend's editor starts it with.
    var initialValue: HADashboardValue {
        switch self {
        case .count: 2
        case .while, .until, .forEach: []
        }
    }
}
