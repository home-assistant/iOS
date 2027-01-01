import Foundation
import HADashboardUIKit

/// A home whose server has the Supervisor, for the Apps pages' previews and tests.
@MainActor
public enum DashboardAppsPreviewFixtures {
    /// The `update` entity of the fixture's Mosquitto broker.
    public static let updateEntityId = "update.mosquitto_broker_update"

    /// The devices the Supervisor's integration registers for its apps, as the device registry
    /// lists them.
    public static let devices: HADashboardValue = [
        ["id": "app-mosquitto", "identifiers": [["hassio", "core_mosquitto"]], "name": "Mosquitto broker"],
    ]

    public static let hass: HomeAssistantSnapshot = {
        var hass = DashboardConfigPreviewFixtures.hass
        hass.components.insert("hassio")
        hass.user = DashboardUser(id: "user", name: "Bruno", isAdmin: true)
        hass.entities[updateEntityId] = DashboardEntityRegistryEntry(
            entityId: updateEntityId,
            deviceId: "app-mosquitto",
            platform: "hassio",
            name: "Update"
        )
        return hass
    }()

    public static let context: DashboardContext = {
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

    /// A host of its own for each page drawn, so that what one page changes is not what the next
    /// reads.
    public static func host() -> DashboardPanelsPreviewHost {
        DashboardPanelsPreviewHost(context: context)
    }
}
