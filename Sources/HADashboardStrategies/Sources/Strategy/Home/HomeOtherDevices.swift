import Foundation
import HADashboardKit

/// Which entities count as "devices that are in no area": the frontend's `OTHER_DEVICES_FILTERS`.
enum HomeOtherDevices {
    static let filters: [EntityFilter] = [
        EntityFilter(
            area: [nil],
            hiddenPlatform: ["automation", "script", "hassio", "backup", "mobile_app", "zone", "person"],
            hiddenDomains: [
                "ai_task", "automation", "configurator", "device_tracker", "event", "geo_location", "notify",
                "persistent_notification", "script", "sun", "tag", "todo", "zone",
                // The Assist entities.
                "assist_satellite", "conversation", "stt", "tts",
            ]
        ),
    ]

    /// A primary entity: neither configuration nor diagnostic.
    static let primaryFilter = EntityFilter(entityCategory: ["none"])
}
