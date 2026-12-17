import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// The live states: a card about one entity hears of that entity, a card that counts across many
/// hears at most once a second.
@MainActor
struct DashboardStateStoreTests {
    private func states(_ entities: [(String, String)]) throws -> HACachedStates {
        let list = try entities.map { try #require(Fixtures.entity($0.0, $0.1)) }
        return HACachedStates(entitiesDictionary: Dictionary(uniqueKeysWithValues: list.map { ($0.entityId, $0) }))
    }

    @Test func itAnswersForTheStatesItWasGiven() throws {
        let light = try #require(Fixtures.entity("light.counter", "on"))
        let store = DashboardStateStore(entities: [light])

        #expect(store.entity("light.counter") == light)
        #expect(store.state("light.counter") == "on")
        #expect(store.state("light.gone") == nil)
        #expect(store.all == [light])
        #expect(store.snapshot["light.counter"] == light)
        #expect(store.revision == 0)
    }

    @Test func whoeverWatchesAnEntityIsToldWhenItChanges() throws {
        let store = DashboardStateStore()
        let light = store.observable(for: "light.counter")
        let fan = store.observable(for: "fan.ceiling")
        #expect(light.entity == nil)
        // The same object every time, so a view that is rebuilt keeps the one it had.
        #expect(store.observable(for: "light.counter") === light)

        store.update(try states([("light.counter", "on"), ("fan.ceiling", "off")]))
        #expect(light.entity?.state == "on")
        #expect(fan.entity?.state == "off")
        // An observable asked for later starts with the state as it is.
        #expect(store.observable(for: "fan.ceiling").entity?.state == "off")

        store.update(try states([("light.counter", "off")]))
        #expect(light.entity?.state == "off")
        // An entity the server no longer has is gone for its watcher too.
        #expect(fan.entity == nil)
    }

    @Test func aChangeIsMadeInsideWhateverTheRendererMovesItsViewsWith() throws {
        let store = DashboardStateStore()
        var transactions: [Bool] = []
        store.transaction = { isFirstStates, change in
            transactions.append(isFirstStates)
            change()
        }

        store.update(try states([("light.counter", "on")]))
        // The states themselves, then the revision the many-entity views watch.
        #expect(transactions == [true, false])
        #expect(store.state("light.counter") == "on")

        store.update(try states([("light.counter", "off")]))
        #expect(transactions == [true, false, false])
        #expect(store.state("light.counter") == "off")
    }

    @Test func manyChangesMoveTheRevisionOnceASecond() async throws {
        let store = DashboardStateStore()

        store.update(try states([("light.counter", "on")]))
        #expect(store.revision == 1)
        store.update(try states([("light.counter", "off")]))
        store.update(try states([("light.counter", "on")]))
        // The first change is told at once, the ones that follow wait for the interval to end.
        #expect(store.revision == 1)

        try await Task.sleep(for: .milliseconds(1300))
        #expect(store.revision == 2)

        // Nothing changed since: nothing more is told.
        try await Task.sleep(for: .milliseconds(1300))
        #expect(store.revision == 2)
    }
}
