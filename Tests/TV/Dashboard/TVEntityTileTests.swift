#if os(tvOS)
@testable import HADashboardTVKit
import Testing

struct TVEntityTileTests {
    private func tile(_ options: [String: HADashboardValue] = [:], entity: String = "light.a") throws -> TVEntityTile {
        var value = options
        value["entity"] = .string(entity)
        return try TVEntityTile(#require(HADashboardTileCard(value: .object(value))))
    }

    @Test(arguments: [Domain.light, .switch, .fan, .scene, .button, .inputBoolean, .valve, .automation])
    func actsWhereTheIconDoesInTheBrowser(domain: Domain) throws {
        let tile = try tile()
        #expect(tile.selectAction(domain: domain) == .toggle)
    }

    @Test(arguments: [Domain.lock, .cover, .alarmControlPanel, .sensor, .climate])
    func opensTheDetailsOfTheRest(domain: Domain) throws {
        let tile = try tile()
        #expect(tile.selectAction(domain: domain) == .moreInfo(entityId: nil))
    }

    @Test func doesWhatItsIconIsConfiguredToDo() throws {
        let configured = try tile(["icon_tap_action": ["action": "navigate", "navigation_path": "/lovelace/1"]])
        #expect(configured.selectAction(domain: .light) == .navigate(path: "/lovelace/1", replace: false))
    }

    /// The tile's own tap is another place in the browser, which the icon's comes before.
    @Test func theIconComesBeforeTheTile() throws {
        let configured = try tile(["tap_action": ["action": "navigate", "navigation_path": "/lovelace/1"]])
        #expect(configured.selectAction(domain: .light) == .toggle)
    }

    @Test(arguments: [Domain.sensor, .lock])
    func anIconWithNothingToDoIsPartOfTheTile(domain: Domain) throws {
        let configured = try tile(["tap_action": ["action": "navigate", "navigation_path": "/lovelace/1"]])
        #expect(configured.selectAction(domain: domain) == .navigate(path: "/lovelace/1", replace: false))
    }

    @Test func anIconThatDoesNothingLeavesTheDetails() throws {
        let configured = try tile(["icon_tap_action": ["action": "none"]])
        #expect(configured.selectAction(domain: .light) == .moreInfo(entityId: nil))
        let inert = try tile(["icon_tap_action": ["action": "none"], "tap_action": ["action": "none"]])
        #expect(inert.selectAction(domain: .light) == .moreInfo(entityId: nil))
    }

    /// Its icon is not a place of its own to tap.
    @Test func aButtonCardDoesWhatItIsConfiguredToDo() throws {
        let card = try #require(HADashboardButtonCard(value: [
            "entity": "light.a", "tap_action": ["action": "navigate", "navigation_path": "/lovelace/1"],
        ]))
        let button = TVEntityTile(card, entity: "light.a")
        #expect(button.selectAction(domain: .light) == .navigate(path: "/lovelace/1", replace: false))
    }

    @Test func aRowWithNoSwitchOnlyOpensDetails() {
        let rows = HADashboardEntitiesCard(value: [
            "entities": ["light.a", ["type": "simple-entity", "entity": "light.a"]],
        ]).entityRows
        #expect(rows.map { TVEntityTile($0).selectAction(domain: .light) } == [.toggle, .moreInfo(entityId: nil)])
    }
}
#endif
