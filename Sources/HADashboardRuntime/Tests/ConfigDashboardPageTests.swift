import Foundation
@testable import HADashboardRuntime
import Testing

/// The pages Home Assistant's settings list on their first screen.
struct ConfigDashboardPageTests {
    @Test func thePagesAreTheFrontendsByItsNames() {
        #expect(ConfigDashboardPage.allCases.map(\.rawValue) == [
            "cloud", "devices", "automations", "areas", "apps", "marketplace", "dashboards", "connectivity",
            "voice_assistants", "people", "system", "tools", "about",
        ])
    }

    @Test func everyPageHasItsOwnAddressAndColour() {
        #expect(Set(ConfigDashboardPage.allCases.map(\.path)).count == ConfigDashboardPage.allCases.count)
        #expect(ConfigDashboardPage.devices.path == "/config/integrations")
        #expect(ConfigDashboardPage.people.path == "/config/person")
        #expect(ConfigDashboardPage.marketplace.path == "/marketplace")
        #expect(
            ConfigDashboardPage.allCases
                .allSatisfy { $0.iconColorHex.count == 7 && $0.iconColorHex.hasPrefix("#") }
        )
        #expect(ConfigDashboardPage.devices.iconColorHex == "#0D47A1")
    }

    @Test func aPlainServerListsWhatIsAlwaysThere() {
        let groups = ConfigDashboardPage.groups(components: [], isAdmin: true)
        #expect(groups == [
            [.devices, .automations, .apps],
            [.connectivity, .voiceAssistants],
            [.system, .tools, .about],
        ])
    }

    @Test func whatAnIntegrationBringsIsListedWithIt() {
        let groups = ConfigDashboardPage.groups(
            components: ["cloud", "zone", "lovelace", "person", "marketplace"],
            isAdmin: true
        )
        #expect(groups == [
            [.cloud, .devices, .automations, .areas, .apps, .marketplace, .dashboards],
            [.connectivity, .voiceAssistants],
            [.people, .system, .tools, .about],
        ])
        // People is listed for either of the two integrations that have users.
        #expect(ConfigDashboardPage.people.isListed(components: ["users"]))
        #expect(!ConfigDashboardPage.people.isListed(components: ["zone"]))
    }

    @Test func nobodyButAnAdministratorHasAnyOfThem() {
        #expect(ConfigDashboardPage.groups(components: ["zone", "lovelace"], isAdmin: false).isEmpty)
    }
}
