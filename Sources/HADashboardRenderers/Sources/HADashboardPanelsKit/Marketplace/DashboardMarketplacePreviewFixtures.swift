import Foundation
import HADashboardUIKit

/// A home whose server runs the Marketplace, for the Marketplace pages' previews and tests.
@MainActor
public enum DashboardMarketplacePreviewFixtures {
    /// The `update` entity of the fixture's solar forecast.
    public static let updateEntityId = "update.solar_forecast_plus_update"
    /// The `update` entity of the fixture's irrigation, whose update was skipped.
    static let skippedUpdateEntityId = "update.garden_irrigation_update"

    /// The devices the Marketplace registers for what it installed, as the device registry lists them.
    static let devices: HADashboardValue = [
        ["id": "marketplace-solar", "identifiers": [["marketplace", "solar-forecast"]]],
        ["id": "marketplace-garden", "identifiers": [["marketplace", "garden-irrigation"]]],
    ]

    private static func hass(runsMarketplace: Bool) -> HomeAssistantSnapshot {
        var hass = DashboardConfigPreviewFixtures.hass
        if runsMarketplace {
            hass.components.insert(MarketplaceEntryStanding.domain)
        }
        hass.user = DashboardUser(id: "user", name: "Bruno", isAdmin: true)
        for (entityId, deviceId) in [
            (updateEntityId, "marketplace-solar"), (skippedUpdateEntityId, "marketplace-garden"),
        ] {
            hass.entities[entityId] = DashboardEntityRegistryEntry(
                entityId: entityId,
                deviceId: deviceId,
                platform: MarketplaceEntryStanding.domain,
                name: "Update"
            )
        }
        return hass
    }

    private static let states = DashboardConfigPreviewFixtures.states + [
        DashboardPreviewFixtures.entity(updateEntityId, "on", [
            "friendly_name": "Solar Forecast Plus update", "installed_version": "v2.3.0", "latest_version": "v2.4.1",
        ]),
        DashboardPreviewFixtures.entity(skippedUpdateEntityId, "off", [
            "friendly_name": "Garden Irrigation update", "installed_version": "1.8.0", "latest_version": "1.9.0",
            "skipped_version": "1.9.0",
        ]),
    ].compactMap { $0 }

    private static func context(runsMarketplace: Bool) -> DashboardContext {
        let context = DashboardContext(
            hass: hass(runsMarketplace: runsMarketplace),
            states: DashboardStateStore(entities: states),
            describer: DashboardPreviewFixtures.describer,
            wording: DashboardWording(
                userData: ["language": "en", "time_zone": "server"],
                translations: DashboardConfigPreviewFixtures.translations,
                timeZone: DashboardPanelsPreviewFixtures.timeZone
            )
        )
        context.connectRenderer()
        return context
    }

    /// A host of its own for each page drawn, so that what one page changes is not what the next
    /// reads.
    public static func host(runsMarketplace: Bool = true) -> DashboardPanelsPreviewHost {
        let host = DashboardPanelsPreviewHost(context: context(runsMarketplace: runsMarketplace))
        host.configAnswer = { $0 == .devices ? devices : nil }
        return host
    }

    /// Words for the categories of the fixtures' integrations, which the app has from the server.
    static func integrationCategoryName(_ slug: String) -> String? {
        ["energy": "Energy", "energy.solar": "Solar", "outdoor": "Outdoor", "outdoor.garden": "Garden"][slug]
    }

    /// Words for how the fixtures' integrations connect, which the app has from the server too.
    static func connectivityName(_ slug: String) -> String? {
        ["cloud": "Cloud", "bluetooth": "Bluetooth"][slug]
    }

    public static let strings: DashboardMarketplaceStrings = {
        let strings = DashboardMarketplaceStrings()
        strings.integrationCategoryName = integrationCategoryName
        strings.connectivityName = connectivityName
        return strings
    }()
}
