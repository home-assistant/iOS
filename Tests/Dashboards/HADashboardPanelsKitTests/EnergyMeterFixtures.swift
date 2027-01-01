import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import HAKit

/// Meters the energy dashboard of ``DashboardsPreviewFixtures`` does not have, with their states
/// and their statistics.
@MainActor
enum EnergyMeterFixtures {
    /// Seven electricity meters, one of them a utility meter made of the first, one gas and one
    /// water meter.
    static let meters: [(id: String, deviceClass: String, source: String?)] = [
        ("sensor.coffee_machine_energy", "energy", nil),
        ("sensor.dishwasher_energy", "energy", nil),
        ("sensor.dryer_energy", "energy", nil),
        ("sensor.freezer_energy", "energy", nil),
        ("sensor.heat_pump_energy", "energy", nil),
        ("sensor.washing_machine_energy", "energy", nil),
        ("sensor.grid_import_daily", "energy", "nativedemo:grid_import"),
        ("sensor.boiler_gas", "gas", nil),
        ("sensor.garden_water", "water", nil),
    ]

    static var context: DashboardContext {
        let entities = meters.compactMap { meter in
            var attributes: [String: Any] = [
                "friendly_name": name(meter.id), "device_class": meter.deviceClass, "state_class": "total_increasing",
            ]
            attributes["source"] = meter.source
            return DashboardPreviewFixtures.entity(meter.id, "1.2", attributes)
        }
        let ids = Set(meters.map(\.id))
        return DashboardContext(
            hass: DashboardConfigPreviewFixtures.hass,
            states: DashboardStateStore(
                entities: DashboardConfigPreviewFixtures.states.filter { !ids.contains($0.entityId) } + entities
            ),
            describer: DashboardPreviewFixtures.describer
        )
    }

    static var statisticIds: HADashboardValue {
        .array((DashboardsPreviewFixtures.statisticIds.arrayValue ?? []) + meters.map { meter in
            [
                "statistic_id": .string(meter.id), "has_sum": true, "has_mean": false, "source": "recorder",
                "name": .string(name(meter.id)),
                "unit_class": meter.deviceClass == "energy" ? "energy" : "volume",
                "statistics_unit_of_measurement": meter.deviceClass == "energy" ? "kWh" : "m³",
            ]
        })
    }

    private static func name(_ id: String) -> String {
        id.dropFirst("sensor.".count).replacingOccurrences(of: "_", with: " ").capitalized
    }
}
