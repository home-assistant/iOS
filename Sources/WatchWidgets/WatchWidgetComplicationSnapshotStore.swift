import Foundation
import WidgetKit

enum WatchWidgetComplicationSnapshotStore {
    static func complication(
        for widgetFamily: WidgetFamily,
        configuredID: String? = nil
    ) -> WatchWidgetComplicationSnapshot? {
        if let configuredID, let configured = configurable().first(where: { $0.recommendationID == configuredID }) {
            return configured
        }

        let snapshots = recommendations()

        let preferredFamilies = WatchComplicationFamily.preferredFamilies(for: widgetFamily)
        for family in preferredFamilies {
            if let snapshot = snapshots.first(where: { $0.family == family.rawValue }) {
                return snapshot
            }
        }

        return snapshots.first
    }

    /// What a complication on the face can be set to: also the hidden ones, for their place to stay empty
    /// rather than go to another. They are not offered.
    static func configurable() -> [WatchWidgetComplicationSnapshot] {
        recommendations() + storedComplications().filter { $0.isHidden == true }
    }

    static func recommendations() -> [WatchWidgetComplicationSnapshot] {
        let stored = storedComplications().filter { $0.isHidden != true }
        return stored.isEmpty ? [.placeholder, .assist] : stored
    }

    private static func storedComplications() -> [WatchWidgetComplicationSnapshot] {
        guard let defaults = UserDefaults(suiteName: WatchWidgetConstants.appGroupID),
              let data = defaults.data(forKey: WatchWidgetConstants.defaultsKey),
              let snapshots = try? JSONDecoder().decode([WatchWidgetComplicationSnapshot].self, from: data) else {
            return []
        }

        return snapshots
    }
}
