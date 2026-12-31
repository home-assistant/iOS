import Foundation
import HAKit
@testable import Shared
import Testing

struct HomeSummaryCalculatorReadEntitiesTests {
    private func calculator() -> HomeSummaryCalculator {
        var data = DashboardServerData()
        data.applyWatchHome([
            DashboardServerData.Key.areas: [
                ["area_id": "kitchen", "name": "Kitchen", "temperature_entity_id": "sensor.kitchen_temperature"],
                ["area_id": "hall", "name": "Hall"],
            ],
        ])
        return HomeSummaryCalculator(hass: data.snapshot(states: []))
    }

    private func card(_ summary: String, alerts: [String] = [], hidden: [String] = []) -> HADashboardHomeSummaryCard {
        HADashboardHomeSummaryCard(value: [
            "summary": .string(summary),
            "alert_entities": .array(alerts.map { ["entity": .string($0)] }),
            "hidden_entities": .array(hidden.map(HADashboardValue.string)),
        ])
    }

    @Test func namesTheEntitiesEachSummaryCounts() {
        let entityIds = calculator().entityIds(
            readBy: [card("climate"), card("alerts", alerts: ["binary_sensor.smoke", "binary_sensor.leak"])],
            state: { _ in nil }
        )

        #expect(entityIds == ["sensor.kitchen_temperature", "binary_sensor.smoke", "binary_sensor.leak"])
    }

    @Test func leavesOutWhatASummaryHides() {
        let entityIds = calculator().entityIds(
            readBy: [card("climate", hidden: ["sensor.kitchen_temperature"])],
            state: { _ in nil }
        )

        #expect(entityIds.isEmpty)
    }

    @Test func handsTheStatesItIsGivenToTheSummaries() {
        var asked: [String] = []
        _ = calculator().entityIds(readBy: [card("climate")]) { entityId in
            asked.append(entityId)
            return "21.5"
        }

        #expect(asked == ["sensor.kitchen_temperature"])
    }

    @Test func noSummariesCountNothing() {
        #expect(calculator().entityIds(readBy: [], state: { _ in "on" }).isEmpty)
    }
}
