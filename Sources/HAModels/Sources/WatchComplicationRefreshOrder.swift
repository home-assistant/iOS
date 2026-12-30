import Foundation

public enum WatchComplicationRefreshOrder {
    public struct LastAttempt: Equatable {
        public let wasLive: Bool
        public let date: Date

        public init(wasLive: Bool, date: Date) {
            self.wasLive = wasLive
            self.date = date
        }
    }

    public static func sorted(_ ids: [String], lastAttempts: [String: LastAttempt]) -> [String] {
        ids.enumerated().sorted { lhs, rhs in
            let left = lastAttempts[lhs.element]
            let right = lastAttempts[rhs.element]
            let leftMissedOut = left?.wasLive != true
            let rightMissedOut = right?.wasLive != true
            if leftMissedOut != rightMissedOut {
                return leftMissedOut
            }
            switch (left?.date, right?.date) {
            case let (leftDate?, rightDate?) where leftDate != rightDate:
                return leftDate < rightDate
            case (nil, _?):
                return true
            case (_?, nil):
                return false
            default:
                return lhs.offset < rhs.offset
            }
        }.map(\.element)
    }
}
