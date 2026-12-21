import Foundation
@testable import Shared
import Testing

struct MagicItemListKeysTests {
    private let lock = MagicItem(id: "lock.front_door", serverId: "1", type: .entity)
    private let light = MagicItem(id: "light.kitchen", serverId: "1", type: .entity)

    @Test func itemsForTheSameEntityGetTheirOwnKeys() {
        let items = [lock, light, lock, lock]
        let expected = ["1-lock.front_door", "1-light.kitchen", "1-lock.front_door#2", "1-lock.front_door#3"]
        #expect(items.itemKeys == expected)
        #expect(items.keyedItems.map(\.key) == items.itemKeys)
        #expect(items.keyedItems.map(\.item.id) == items.map(\.id))
        #expect(Set(items.itemKeys).count == items.count)
    }

    @Test func itemsOnDifferentServersKeepTheirPlainKeys() {
        let other = MagicItem(id: "lock.front_door", serverId: "2", type: .entity)
        #expect([lock, other].itemKeys == ["1-lock.front_door", "2-lock.front_door"])
    }

    @Test func storedIndexPrefersThePositionThatHoldsTheItem() {
        let items = [lock, light, lock]
        #expect(items.storedIndex(of: lock, preferring: 2) == 2)
        #expect(items.storedIndex(of: lock, preferring: 0) == 0)
        #expect(items.storedIndex(of: lock) == 0)
    }

    @Test func storedIndexFallsBackToTheFirstMatch() {
        let items = [light, lock]
        #expect(items.storedIndex(of: lock, preferring: 0) == 1)
        #expect(items.storedIndex(of: lock, preferring: 7) == 1)
        let unknown = MagicItem(id: "light.unknown", serverId: "1", type: .entity)
        #expect(items.storedIndex(of: unknown, preferring: 0) == nil)
    }
}
