import HADashboardUIKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The pages of Home Assistant's settings under the ones its first screen lists, as a search finds them.
struct NativeSettingsSubpageTests {
    private func hass(isAdmin: Bool = true, _ components: Set<String> = []) -> HomeAssistantSnapshot {
        HomeAssistantSnapshot(components: components, user: DashboardUser(id: "u", isAdmin: isAdmin))
    }

    /// Each leads to a page the app draws, with a name and an address of its own.
    @Test func everyPageIsOneTheAppDraws() {
        let pages = NativeSettingsSubpage.allCases
        for page in pages {
            #expect(NativeSettingsPage(address: page.address) != nil, "\(page.address)")
            #expect(!page.title.isEmpty)
        }
        #expect(Set(pages.map(\.address)).count == pages.count)
        #expect(Set(pages.map(\.title)).count == pages.count)
        #expect(Set(pages).isSuperset(of: SystemSettingsPage.allCases.map(NativeSettingsSubpage.system)))
    }

    @Test func thePagesOfAnIntegrationNeedIt() {
        let bare = NativeSettingsSubpage.listed(hass: hass())
        #expect(bare.contains(.labels))
        #expect(bare.contains(.system(.logs)))
        let integrations: [(String, NativeSettingsSubpage)] = [
            ("scene", .scenes), ("script", .scripts), ("zone", .zones), ("tag", .tags), ("energy", .energy),
            ("dhcp", .dhcp), ("ssdp", .ssdp), ("zeroconf", .zeroconf), ("backup", .system(.backup)),
        ]
        for (component, page) in integrations {
            #expect(!bare.contains(page), "\(component)")
            #expect(NativeSettingsSubpage.listed(hass: hass([component])).contains(page), "\(component)")
        }
    }

    @Test func theyAreAnAdministrators() {
        #expect(NativeSettingsSubpage.listed(hass: hass(isAdmin: false, ["backup"])).isEmpty)
        #expect(NativeSettingsSubpage.listed(hass: nil).isEmpty)
    }

    @Test func aPageIsFoundByItsName() {
        let listed = NativeSettingsSubpage.listed(hass: hass(["backup"]))
        #expect(NativeSettingsSubpage.found("back", in: listed) == [.system(.backup)])
        #expect(NativeSettingsSubpage.found("  ", in: listed).isEmpty)
        #expect(NativeSettingsSubpage.found("no such page", in: listed).isEmpty)
        // The app's search has it too, and opens its address.
        let item = NativeHomeSearchSettings.items(hass: hass(["backup"]))
            .first { $0.title == NativeSettingsSubpage.system(.backup).title }
        #expect(item?.target == .page("/config/backup"))
        #expect(item?.secondary == L10n.Settings.NavigationBar.title)
    }
}
