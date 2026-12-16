import Foundation

/// One state an entity was in, and when it entered it.
public struct DashboardHistoryPoint: Equatable {
    public let date: Date
    public let state: String

    public init(date: Date, state: String) {
        self.date = date
        self.state = state
    }
}
