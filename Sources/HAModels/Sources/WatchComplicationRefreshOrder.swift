import Foundation

public enum WatchComplicationRefreshOrder {
    public static func sorted(_ ids: [String], lastLive: [String: Date]) -> [String] {
        ids.enumerated().sorted { lhs, rhs in
            switch (lastLive[lhs.element], lastLive[rhs.element]) {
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
