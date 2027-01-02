@testable import Shared
import Testing

/// Whether the watch offers to add an entity of an area, or says that it is there already.
struct WatchConfigHasItemTests {
    private let config = WatchConfig(items: [
        MagicItem(id: "light.kitchen", serverId: "1", type: .entity),
        MagicItem(id: "script.good_night", serverId: "1", type: .script),
        MagicItem(id: "folder", serverId: "", type: .folder, items: [
            MagicItem(id: "lock.front_door", serverId: "1", type: .entity),
        ]),
    ])

    @Test(arguments: ["light.kitchen", "script.good_night", "lock.front_door"])
    func findsAnEntityWhereverItIs(entityId: String) {
        #expect(config.hasItem(forEntityId: entityId, serverId: "1"))
    }

    @Test func anotherServersEntityIsAnotherEntity() {
        #expect(!config.hasItem(forEntityId: "light.kitchen", serverId: "2"))
        #expect(!config.hasItem(forEntityId: "lock.front_door", serverId: "2"))
    }

    @Test func doesNotFindWhatIsNotThere() {
        #expect(!config.hasItem(forEntityId: "light.bedroom", serverId: "1"))
        #expect(!WatchConfig().hasItem(forEntityId: "light.kitchen", serverId: "1"))
    }
}
