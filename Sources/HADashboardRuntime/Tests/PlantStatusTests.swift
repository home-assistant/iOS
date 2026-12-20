@testable import HADashboardRuntime
import HAKit
import Testing

/// A plant card's readings, and how full a battery is.
struct PlantStatusTests {
    @Test func aPlantsReadingsAreItsKnownAttributesInTheFrontendsOrder() throws {
        let plant = try #require(Fixtures.entity("plant.basil", "problem", [
            "battery": 4,
            "moisture": 12,
            "conductivity": 300,
            "problem": "moisture low",
            "sensors": ["moisture": "sensor.basil_moisture"],
            "unit_of_measurement_dict": ["moisture": "%", "conductivity": "µS/cm"],
            "max_moisture": 60,
        ]))
        #expect(PlantStatusReading.readings(of: plant) == [
            PlantStatusReading(
                attribute: .moisture, sensorEntityId: "sensor.basil_moisture", value: "12", unit: "%", isProblem: true
            ),
            PlantStatusReading(
                attribute: .conductivity, sensorEntityId: nil, value: "300", unit: "µS/cm", isProblem: false
            ),
            PlantStatusReading(attribute: .battery, sensorEntityId: nil, value: "4", unit: nil, isProblem: false),
        ])
        #expect(PlantAttribute.allCases.map(\.rawValue) == [
            "moisture", "temperature", "brightness", "conductivity", "battery",
        ])
    }

    @Test func aBatteryIsInTheFrontendsBandsWithTheIconOfItsTenth() {
        #expect(BatteryLevel(level: "70") == .high)
        #expect(BatteryLevel(level: "30") == .medium)
        #expect(BatteryLevel(level: "29.9") == .low)
        #expect(BatteryLevel(level: "unknown") == nil)
        #expect(BatteryLevel.icon(level: "5").name == MaterialDesignIcons.batteryAlertVariantOutlineIcon.name)
        #expect(BatteryLevel.icon(level: "44").name == MaterialDesignIcons.battery40Icon.name)
        #expect(BatteryLevel.icon(level: "96").name == MaterialDesignIcons.batteryIcon.name)
        #expect(BatteryLevel.icon(level: "x").name == MaterialDesignIcons.batteryUnknownIcon.name)
    }
}
