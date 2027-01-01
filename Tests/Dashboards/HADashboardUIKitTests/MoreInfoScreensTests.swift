import Foundation
@testable import HADashboardUIKit
import Testing

/// The screens behind the buttons of an entity's details: what they show and what they send.
@MainActor
struct MoreInfoScreensTests {
    // MARK: - Which buttons

    @Test func theScreensAreTheFrontends() {
        #expect(DashboardMoreInfoRoute.allCases.map(\.rawValue) == [
            "history",
            "settings",
            "related",
            "details",
            "add_to",
            "vacuum_clean_areas",
            "favorites",
            "copy_favorites",
        ])
    }

    // MARK: - Settings

    private func draft(_ fields: [String: Any]) -> EntitySettingsDraft {
        EntitySettingsDraft(entry: HADashboardValue(any: fields))
    }
}
