import Foundation

/// One state an entity was in, and when it entered it.
struct DashboardHistoryPoint: Equatable {
    let date: Date
    let state: String
}
