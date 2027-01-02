@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// What the energy cards of a dashboard are read again for, and which answer they show.
@MainActor
struct DashboardEnergyCollectionTests {
    /// Holds the answers back until the test lets them go, oldest first. On the main actor, as the answers
    /// are held from several tasks at once.
    @MainActor
    private final class Gate {
        private(set) var held: [CheckedContinuation<Void, Never>?] = []

        func hold() async {
            await withCheckedContinuation { held.append($0) }
        }

        func open(_ index: Int) {
            held[index]?.resume()
            held[index] = nil
        }

        func wait(for count: Int) async throws {
            try await SlowSaveServer<Void>.wait(until: { held.count >= count }, "Read \(count) was not asked for")
        }
    }

    private func collection() -> DashboardEnergyCollection {
        DashboardEnergyCollection(timeZone: .gmt, now: DashboardPanelsPreviewFixtures.morning.start)
    }

    private func dayBefore(_ collection: DashboardEnergyCollection) -> EnergyDateRange {
        collection.range.shifted(forward: false, calendar: collection.calendar)
    }

    @Test func anotherConfigurationIsReadAgain() {
        let collection = collection()
        var preferences = DashboardPanelsPreviewFixtures.energyPreferences
        let before = collection.loadKey(preferences)
        #expect(collection.loadKey(preferences) == before)
        preferences.gridImport.append("sensor.another_meter")
        #expect(collection.loadKey(preferences) != before)
    }

    @Test func thePeriodPickedLastIsTheOneShown() async throws {
        let (collection, host, gate) = (collection(), DashboardPanelsPreviewHost(), Gate())
        host.beforeEnergyInfo = gate.hold
        let first = Task { await collection.load(host: host) }
        try await gate.wait(for: 1)
        collection.range = dayBefore(collection)
        let second = Task { await collection.load(host: host) }
        try await gate.wait(for: 2)

        gate.open(0)
        await first.value
        #expect(collection.data == nil)
        #expect(collection.isLoading)
        gate.open(1)
        await second.value
        #expect(collection.data != nil)
        #expect(!collection.isLoading)
    }

    /// There and back before the first answer: the first read of the period does not stand for the last.
    @Test func aPeriodComeBackToIsReadForItself() async throws {
        let (collection, host, gate) = (collection(), DashboardPanelsPreviewHost(), Gate())
        host.beforeEnergyInfo = gate.hold
        let today = collection.range
        let tasks = [today, dayBefore(collection), today].enumerated().map { index, range in
            Task {
                try await gate.wait(for: index)
                collection.range = range
                await collection.load(host: host)
            }
        }
        try await gate.wait(for: 3)
        gate.open(0)
        gate.open(1)
        try await tasks[0].value
        try await tasks[1].value
        #expect(collection.data == nil)
        #expect(collection.isLoading)
        gate.open(2)
        try await tasks[2].value
        #expect(collection.data != nil)
        #expect(!collection.isLoading)
    }

    @Test func comingBackToWhatIsShownLetsGoOfTheOther() async throws {
        let (collection, host, gate) = (collection(), DashboardPanelsPreviewHost(), Gate())
        await collection.load(host: host)
        let today = collection.range
        host.beforeEnergyInfo = gate.hold
        collection.range = dayBefore(collection)
        let other = Task { await collection.load(host: host) }
        try await gate.wait(for: 1)
        collection.range = today
        await collection.load(host: host)
        #expect(!collection.isLoading)
        gate.open(0)
        await other.value
        // Still today's: asked for again, it is there.
        host.beforeEnergyInfo = nil
        await collection.load(host: host)
        #expect(collection.data != nil)
        #expect(!collection.isLoading)
    }
}
