#if os(watchOS)
import Foundation
@testable import HADashboardWatchKit
import Testing

// swiftformat:disable hoistAwait hoistTry

struct WatchEntityTileTests {
    private func tile(_ yaml: String) throws -> WatchEntityTile? {
        try WatchEntityTile(HADashboardParser.card(yaml: yaml).content)
    }

    @Test(arguments: [
        "tile", "button", "entity", "gauge", "sensor", "light", "thermostat", "humidifier", "weather-forecast",
        "media-control", "picture-entity", "alarm-panel", "plant-status", "alert",
    ])
    func everyCardAboutOneEntityIsATile(type: String) throws {
        #expect(try tile("type: \(type)\nentity: light.a")?.entity == "light.a")
    }

    @Test func aCardAboutSomethingElseIsNot() throws {
        #expect(try tile("type: heading\nheading: Lights") == nil)
        #expect(try tile("type: button\nname: Leave") == nil)
    }

    /// As in the browser: a light's icon toggles it, a sensor's does nothing, and the card can say otherwise.
    @Test func theIconActsWhereItDoesInTheBrowser() throws {
        let plain = try #require(try tile("type: tile\nentity: light.a"))
        #expect(plain.iconAction(domain: .light) == .toggle)
        #expect(plain.iconAction(domain: .scene) == .toggle)
        #expect(plain.iconAction(domain: .lock) == nil)
        #expect(plain.iconAction(domain: .sensor) == nil)
        let silent = try #require(try tile("type: tile\nentity: light.a\nicon_tap_action: {action: none}"))
        #expect(silent.iconAction(domain: .light) == nil)
    }

    @Test func onlyPagesThereAreAreOffered() {
        let navigation = WatchDashboardNavigation { $0 == "areas-kitchen" }
        #expect(navigation.isAvailable(.navigate(path: "areas-kitchen", replace: false)))
        #expect(!navigation.isAvailable(.navigate(path: "/energy", replace: false)))
        #expect(navigation.isAvailable(.toggle))
        #expect(!navigation.isAvailable(.url(path: "https://example.com")))
        #expect(!navigation.isAvailable(HADashboardAction.none))
        #expect(!navigation.isAvailable(nil))
    }

    @Test func markdownIsReadLineByLine() {
        let lines = WatchMarkdown.lines(of: "# Title\n\nSome **bold** text\n- One\n<ha-icon></ha-icon>")
        #expect(lines.map { String($0.text.characters) } == ["Title", "Some bold text", "• One"])
        #expect(lines.map(\.isHeading) == [true, false, false])
    }
}
#endif
