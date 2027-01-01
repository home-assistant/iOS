import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI
import Testing

/// The activity of a device's page, and the switches of its entities.
@MainActor
struct DashboardDeviceActivityTests {
    @Test func showMoreOpensTheActivityPageOnTheDeviceFromYesterday() throws {
        let now = try #require(ISO8601DateFormatter().date(from: "2026-06-02T15:30:00Z"))
        let section = DashboardDeviceActivitySection(deviceId: "lamp", events: [], now: now) { _ in }
        let page = HistoryPageAddress(address: section.address(timeZone: .gmt))

        #expect(section.address(timeZone: .gmt).hasPrefix("/logbook?"))
        #expect(page.target.deviceIds == ["lamp"])
        #expect(page.start == ISO8601DateFormatter().date(from: "2026-06-01T00:00:00Z"))
    }

    @Test func onlyAnAvailableEntityThatSwitchesHasASwitch() {
        func toggle(_ entityId: String, _ state: String) -> DashboardEntityRowToggle? {
            DashboardEntityRowToggle(entity: DashboardPreviewFixtures.entity(entityId, state, [:]))
        }
        #expect(toggle("light.lamp", "on") != nil)
        #expect(toggle("switch.plug", "unknown") != nil)
        #expect(toggle("switch.plug", "unavailable") == nil)
        #expect(toggle("sensor.power", "12") == nil)
        #expect(DashboardEntityRowToggle(entity: nil) == nil)
    }
}
