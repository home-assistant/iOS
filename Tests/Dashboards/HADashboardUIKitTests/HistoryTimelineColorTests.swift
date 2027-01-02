@testable import HADashboardUIKit
import HAKit
import Testing

/// The colours of the stretches of a history timeline: the frontend's `computeTimelineColor`.
@MainActor
struct HistoryTimelineColorTests {
    private func entity(_ entityId: String, _ attributes: [String: Any] = [:]) throws -> HAEntity {
        try #require(DashboardPreviewFixtures.entity(entityId, "on", attributes))
    }

    @Test func unavailableAndUnknownHaveColoursOfTheirOwn() throws {
        let light = try entity("light.ceiling")

        #expect(HistoryTimelineColor.variable(forState: "unavailable", of: light) == .historyUnavailableColor)
        #expect(HistoryTimelineColor.variable(forState: "unknown", of: light) == .historyUnknownColor)
    }

    @Test func aStateTheThemeColoursTakesThatColour() throws {
        let light = try entity("light.ceiling")
        let lock = try entity("lock.front_door")

        #expect(HistoryTimelineColor.variable(forState: "on", of: light) == .stateLightActiveColor)
        #expect(HistoryTimelineColor.variable(forState: "unlocked", of: lock) == .stateLockUnlockedColor)
    }

    @Test func anOptionTakesTheChartColourAtItsPlace() throws {
        let select = try entity("select.mode", ["options": ["eco", "comfort", "boost"]])

        #expect(HistoryTimelineColor.variable(forState: "eco", of: select) == .color1)
        #expect(HistoryTimelineColor.variable(forState: "boost", of: select) == .color3)
    }

    @Test func anyOtherStateKeepsTheChartColourItWasFirstGiven() throws {
        let sensor = try entity("sensor.washer_phase")

        let first = HistoryTimelineColor.variable(forState: "timeline-test-rinse", of: sensor)
        let second = HistoryTimelineColor.variable(forState: "timeline-test-spin", of: sensor)

        #expect(first != second)
        #expect(first.rawValue.hasPrefix("--color-"))
        #expect(HistoryTimelineColor.variable(forState: "timeline-test-rinse", of: sensor) == first)
    }

    @Test func aPersonInAZoneIsNotColouredAsBeingHome() throws {
        let person = try entity("person.bruno")

        #expect(HistoryTimelineColor.variable(forState: "home", of: person) != HistoryTimelineColor.variable(
            forState: "Office",
            of: person
        ))
        #expect(HistoryTimelineColor.variable(forState: "Office", of: person).rawValue.hasPrefix("--color-"))
    }
}
