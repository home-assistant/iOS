import Foundation
import HADashboardRuntime
import SnapshotTesting

extension Snapshotting where Value == HADashboardValue, Format == String {
    /// A dashboard configuration as the JSON a server would send for it, keys sorted, one value
    /// a line: what a renderer is handed, readable in a diff.
    static var dashboardJSON: Snapshotting {
        var strategy = SimplySnapshotting.lines.pullback { (value: HADashboardValue) in
            let data = (try? JSONSerialization.data(
                withJSONObject: value.anyValue,
                options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes, .fragmentsAllowed]
            )) ?? Data()
            return String(decoding: data, as: UTF8.self)
        }
        strategy.pathExtension = "json"
        return strategy
    }
}
