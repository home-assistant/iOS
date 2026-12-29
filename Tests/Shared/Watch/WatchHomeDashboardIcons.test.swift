@testable import Shared
import Testing

struct WatchHomeDashboardIconsTests {
    private static let icons: EntityComponentIconsMap = [
        "lock": ["_": EntityComponentIcon(defaultIcon: "mdi:lock", state: ["unlocked": "mdi:lock-open"], range: nil)],
        "sensor": ["battery": EntityComponentIcon(defaultIcon: "mdi:battery", state: nil,
                                                  range: ["10": "mdi:battery-10"])],
    ]

    @Test func comeBackAsTheyWere() {
        let responses = WatchHomeDashboardIcons.adding(Self.icons, to: ["areas": ["kitchen"]])
        #expect(WatchHomeDashboardIcons.icons(in: responses) == Self.icons)
        #expect(responses["areas"] == ["kitchen"])
    }

    @Test func addingNoneKeepsWhatIsThere() {
        let responses = WatchHomeDashboardIcons.adding(Self.icons, to: [:])
        #expect(WatchHomeDashboardIcons.adding(nil, to: responses) == responses)
        #expect(WatchHomeDashboardIcons.adding([:], to: responses) == responses)
    }

    @Test func areNoneWhenNotCarriedOrUnreadable() {
        #expect(WatchHomeDashboardIcons.icons(in: [:]) == nil)
        #expect(WatchHomeDashboardIcons.icons(in: ["entity_component_icons": "text"]) == nil)
        #expect(WatchHomeDashboardIcons.icons(in: ["entity_component_icons": ["lock": "text"]]) == nil)
    }
}
