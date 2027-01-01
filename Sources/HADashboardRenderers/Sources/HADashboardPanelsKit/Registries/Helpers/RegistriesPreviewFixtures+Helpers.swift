import HADashboardUIKit
import SwiftUI

public extension RegistriesPreviewFixtures {
    /// What the server answers a request about the helpers, `nil` for any other: the fixture
    /// home's helpers of a domain, and a helper created or updated as the server lists it.
    internal static func helpersAnswer(_ request: RegistriesServerRequest) -> HADashboardValue? {
        switch request {
        case let .helpers(domain):
            .array(helpers(domain).map(HADashboardValue.object))
        case let .createHelper(_, values):
            .object(values.merging(["id": "new_helper"]) { _, id in id })
        case let .updateHelper(_, id, changes):
            .object(changes.merging(["id": .string(id)]) { _, id in id })
        case .deleteHelper:
            .null
        default:
            nil
        }
    }

    /// The fixture home's helpers of a domain, as `<domain>/list` answers. Those of the home's
    /// helper entities have the entity's unique id as their id; the counter of the home was set
    /// up in YAML, so the server lists none.
    static func helpers(_ domain: HelperDomain) -> [[String: HADashboardValue]] {
        switch domain {
        case .inputBoolean:
            [["id": "input_boolean.guest_mode-unique", "name": "Guest mode", "icon": "mdi:account-clock"]]
        case .inputButton:
            [["id": "doorbell", "name": "Ring the doorbell", "icon": "mdi:bell-ring"]]
        case .inputText:
            [["id": "welcome_message", "name": "Welcome message", "min": 0, "max": 100, "mode": "text"]]
        case .inputNumber:
            [[
                "id": "input_number.target_temperature-unique",
                "name": "Target temperature",
                "icon": "mdi:thermometer",
                "min": 15,
                "max": 25,
                "step": 0.5,
                "mode": "slider",
                "unit_of_measurement": "°C",
            ]]
        case .inputDatetime:
            [["id": "wake_up", "name": "Wake up", "has_date": false, "has_time": true]]
        case .inputSelect:
            [["id": "house_mode", "name": "House mode", "options": ["Home", "Away", "Night"]]]
        case .counter:
            []
        case .timer:
            [["id": "timer.laundry-unique", "name": "Laundry", "duration": "1:30:00", "restore": false]]
        case .schedule:
            [[
                "id": "heating",
                "name": "Heating",
                "icon": "mdi:radiator",
                "monday": workday,
                "tuesday": workday,
                "wednesday": workday,
                "thursday": workday,
                "friday": workday,
                "saturday": [["from": "08:00:00", "to": "00:00:00", "data": ["temperature": 21]]],
                "sunday": [],
            ]]
        }
    }

    /// The first of the fixture home's helpers of a domain.
    static func helper(_ domain: HelperDomain) -> [String: HADashboardValue]? {
        helpers(domain).first
    }

    private static let workday: HADashboardValue = [
        ["from": "06:30:00", "to": "08:30:00"],
        ["from": "17:00:00", "to": "22:00:00"],
    ]

    /// The fixture home with the helpers' integrations set up, as a server that has them is.
    @MainActor static let helpersContext: DashboardContext = {
        var hass = DashboardConfigPreviewFixtures.hass
        hass.components.formUnion(HelperDomain.allCases.map(\.rawValue))
        let context = DashboardContext(
            hass: hass,
            states: DashboardStateStore(entities: DashboardConfigPreviewFixtures.states),
            describer: DashboardPreviewFixtures.describer,
            wording: DashboardWording(
                userData: ["language": "en", "time_zone": "server"],
                translations: DashboardConfigPreviewFixtures.translations,
                timeZone: DashboardPanelsPreviewFixtures.timeZone
            )
        )
        context.connectRenderer()
        return context
    }()
}
