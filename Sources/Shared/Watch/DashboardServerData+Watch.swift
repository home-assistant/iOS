import Foundation

public extension DashboardServerData {
    /// Leaves the user's favorites and the suggested entities out of the overview. They are too much for a
    /// watch, whose own items the user puts at the top.
    mutating func hideHomeEntityTiles() {
        let home = (systemData(.home) ?? [:]).merging([
            "favorite_entities": .null,
            "hide_suggested_entities": true,
        ])
        _ = setSystemData(home, for: .home)
    }
}
