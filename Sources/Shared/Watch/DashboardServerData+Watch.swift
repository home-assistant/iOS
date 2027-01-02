#if !os(macOS)
import Foundation

public extension DashboardServerData {
    /// Takes what the phone sent for the watch's Home, see `WatchHomeDashboardStore`.
    ///
    /// The user's favorites and the suggested entities are left out of the overview: they are too much for a
    /// watch, whose own items the user puts at the top.
    mutating func applyWatchHome(_ responses: [String: HADashboardValue]) {
        applyServer(responses)
        applyRegistries(responses)
        let home = (systemData(.home) ?? [:]).merging([
            "favorite_entities": .null,
            "hide_suggested_entities": true,
        ])
        _ = setSystemData(home, for: .home)
    }
}
#endif
