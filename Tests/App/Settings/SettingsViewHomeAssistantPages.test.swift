@testable import HomeAssistant
@testable import Shared
import Testing

/// Home Assistant's pages among the settings, while the App Labs native home is on.
struct SettingsViewHomeAssistantPagesTests {
    /// Settings opened before the server said who the user is list no page of Home Assistant's,
    /// and list them once it has.
    @Test func thePagesComeOnceTheServerSaysWhoTheUserIs() {
        #expect(SettingsView.homeAssistantPageGroups(hass: nil).isEmpty)

        let admin = HomeAssistantSnapshot(user: DashboardUser(id: "u", isAdmin: true))
        let groups = SettingsView.homeAssistantPageGroups(hass: admin)

        #expect(groups.joined().contains(.devices))
    }

    /// The companion app's own list leaves Home Assistant's pages out, so a search finding only
    /// those finds nothing there.
    @Test func onlyThePagesShownCountAsFound() {
        let groups = SettingsView.homeAssistantPageGroups(hass: HomeAssistantSnapshot(user: DashboardUser(
            id: "u",
            isAdmin: true
        )))
        let query = ConfigDashboardPage.devices.title

        #expect(SettingsView.homeAssistantPagesMatch(groups, searchQuery: query))
        #expect(!SettingsView.homeAssistantPagesMatch([], searchQuery: query))
    }
}
