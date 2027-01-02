#if os(tvOS)
import Foundation
@testable import HADashboardTVKit
import SwiftUI
import Testing

@MainActor
struct TVEnergyTests {
    private let zone = TimeZone(identifier: "Europe/Amsterdam") ?? .current

    private func date(_ text: String) throws -> Date {
        try #require(ISO8601DateFormatter().date(from: text))
    }

    // MARK: - The period

    @Test func itOpensOnTodayAndMovesByItsLength() throws {
        let now = try date("2026-12-24T12:00:00Z")
        let collection = TVEnergyCollection(timeZone: zone, now: now)
        #expect(collection.length == .day)
        #expect(collection.period == .hour)
        let today = collection.range
        collection.move(forward: false)
        #expect(collection.range.end == today.start.addingTimeInterval(-0.001))
        collection.move(forward: true)
        #expect(collection.range == today)
    }

    @Test func aLengthHoldsWhatIsShown() throws {
        let now = try date("2026-12-24T12:00:00Z")
        let collection = TVEnergyCollection(timeZone: zone, now: now)
        for (length, period) in [
            (EnergyPeriod.week, EnergyStatisticsPeriod.day), (.month, .day), (.year, .month), (.day, .hour),
        ] {
            collection.show(length, now: now)
            #expect(collection.length == length)
            #expect(collection.period == period)
            #expect(collection.range.start <= now && now <= collection.range.end)
        }
        // From last month's page, a week is one of that month's.
        collection.show(.month, now: now)
        collection.move(forward: false)
        collection.show(.week, now: now)
        #expect(collection.range.end < now)
    }

    /// In the first hour of a day a collection opens on the day before, and the first card to follow it only
    /// moves it to today.
    private func collectionOnToday() -> TVEnergyCollection {
        let collection = TVEnergyCollection(timeZone: zone)
        collection.show(collection.range.containingNow(calendar: collection.calendar))
        return collection
    }

    /// Waits for what the cards bring about, for a while: what is expected of it then says it did not come.
    private func wait(until isMet: () -> Bool) async {
        let deadline = ContinuousClock.now + .seconds(20)
        while !isMet(), ContinuousClock.now < deadline {
            await Task.yield()
        }
    }

    /// What was read of one period is not shown under another.
    @Test func anotherPeriodStartsWithNothingRead() async throws {
        let context = DashboardContext()
        context.energyPreferences = EnergyDashboardPreferences(sources: [
            .solar(EnergySolarSource(statistic: "solar")),
        ])
        context.loadStatisticsDuringPeriod = { request in
            ["solar": [DashboardStatisticsPoint(start: request.start, end: request.start, change: 1)]]
        }
        let collection = collectionOnToday()
        let card = Task { await collection.follow(context) }
        await wait { collection.data != nil }
        card.cancel()
        #expect(collection.data != nil)
        collection.move(forward: false)
        #expect(collection.data == nil)
        #expect(!collection.hasFailed)
    }

    /// Many cards ask when a page appears, and again each time it is drawn.
    @Test func cardsThatAskTogetherAreReadForOnce() async throws {
        let context = DashboardContext()
        context.energyPreferences = EnergyDashboardPreferences(sources: [
            .solar(EnergySolarSource(statistic: "solar")),
            .water(EnergyResourceSource(statistic: "water")),
        ])
        var requests: [DashboardStatisticsRequest] = []
        context.loadStatisticsDuringPeriod = { request in
            requests.append(request)
            await Task.yield()
            return Dictionary(uniqueKeysWithValues: request.statisticIds.map {
                ($0, [DashboardStatisticsPoint(start: request.start, end: request.start, change: 0.25)])
            })
        }
        context.loadStatisticsMetadata = { ids in
            Dictionary(uniqueKeysWithValues: ids.map {
                ($0, DashboardStatisticMetadata(statisticId: $0, unit: $0 == "water" ? "m³" : "kWh"))
            })
        }
        let collection = collectionOnToday()
        let cards = (0 ..< 4).map { _ in Task { await collection.follow(context) } }
        await wait { collection.data != nil }
        cards.forEach { $0.cancel() }
        #expect(requests.count == 1)
        #expect(requests.first?.units == ["energy": "kWh"])
        #expect(requests.first?.types == [.change])
        let data = try #require(collection.data)
        #expect(data.changes.total(["solar"]) == 0.25)
        // Water is in litres, whatever the recorder keeps it in.
        #expect(data.changes.total(["water"]) == 250)
        #expect(data.unit(of: ["water"], fallback: "") == "L")
        #expect(data.unit(of: ["nothing"], fallback: "m³") == "m³")
        #expect(!collection.hasFailed)
    }

    @Test func aServerThatDoesNotAnswerIsSaid() async {
        let context = DashboardContext()
        context.energyPreferences = EnergyDashboardPreferences(sources: [
            .solar(EnergySolarSource(statistic: "solar")),
        ])
        let collection = collectionOnToday()
        let card = Task { await collection.follow(context) }
        await wait { collection.hasFailed }
        card.cancel()
        #expect(collection.hasFailed)
        #expect(collection.data == nil)
    }

    @Test func cardsOfAKeyShareACollection() {
        let collections = TVEnergyCollections()
        let own = collections.collection(for: "energy_garage", timeZone: zone)
        #expect(collections.collection(for: "energy_garage", timeZone: zone) === own)
        #expect(collections.collection(for: nil, timeZone: zone) !== own)
        #expect(
            collections.collection(for: nil, timeZone: zone)
                === collections.collection(for: EnergyCard.defaultCollectionKey, timeZone: zone)
        )
    }

    // MARK: - Drawing

    @Test func everyKindOfCardHasAPlace() throws {
        for kind in HADashboardEnergyCardKind.allCases where kind != .unknown {
            let view = HADashboardParser.view(from: ["cards": [["type": .string(kind.rawValue)]]])
            let card = try #require(view.cards.first)
            #expect(card.isOnTV(showsCustomCards: false))
            #expect([6, 12, 24].contains(card.tvColumns))
        }
        // A row of buttons has the whole width whatever it asks for.
        let narrow = HADashboardParser.view(from: [
            "cards": [["type": "energy-date-selection", "grid_options": ["columns": 6]]],
        ])
        #expect(narrow.cards.first?.tvColumns == 24)
    }

    @Test func powerIsPiledUpOverAndUnderNothing() throws {
        let preferences = EnergyDashboardPreferences(sources: [
            .grid(EnergyGridSource(importStatistic: "grid", rateStatistic: "grid.w")),
            .solar(EnergySolarSource(statistic: "solar", rateStatistic: "solar.w")),
            .battery(EnergyBatterySource(rateStatistic: "battery.w")),
        ])
        let start = try date("2026-12-24T12:00:00Z")
        func points(_ value: Double) -> [DashboardStatisticsPoint] {
            [DashboardStatisticsPoint(start: start, end: start, mean: value)]
        }
        let series = TVEnergyPowerGraphCard.series(
            of: EnergyPowerProfile(preferences: preferences, statistics: [
                "grid.w": points(-1), "solar.w": points(4), "battery.w": points(-2),
            ]),
            name: { "\($0)" },
            color: { _ in .red }
        )
        #expect(series.map(\.name) == ["solar", "batteryIn", "gridReturn"])
        #expect(series.map { $0.bands[0].low } == [0, -2, -3])
        #expect(series.map { $0.bands[0].high } == [4, 0, -2])
        // What is read is how much, and not which way it is drawn.
        #expect(series.map { $0.points[0].value } == [4, 2, 1])
        let plot = TVGraph.Plot(id: "", unit: nil, kind: .flows, series: series)
        let domain = TVGraphScale.domain(of: plot)
        #expect(domain.lowerBound < -3 && domain.lowerBound > -4)
        #expect(domain.upperBound > 4 && domain.upperBound < 5)
    }

    @Test func aScaleHasTheDecimalsItNeeds() {
        #expect(TVGraphScale.fractionDigits(of: 0 ... 20) == 1)
        #expect(TVGraphScale.fractionDigits(of: 0 ... 0.2) == 2)
        #expect(TVGraphScale.fractionDigits(of: 0 ... 0.02) == 3)
    }

    @Test func theDistributionIsAsTallAsWhatIsInIt() {
        let everything = TVEnergyDistributionLayout(nodes: Set(TVEnergyDistributionLayout.Node.allCases))
        #expect(everything.height == 490)
        #expect(everything.center(of: .water).y > everything.center(of: .home).y)
        for flow in EnergyDistributionFlow.allCases {
            #expect(everything.path(of: flow) != nil)
        }
        let grid = TVEnergyDistributionLayout(nodes: [.grid, .home])
        #expect(grid.height == 164)
        #expect(grid.path(of: .gridToHome) != nil)
        #expect(grid.path(of: .solarToHome) == nil)
        #expect(grid.path(from: .gas) == nil)
        // Water takes the place of the gas there is not.
        let water = TVEnergyDistributionLayout(nodes: [.grid, .home, .water])
        #expect(water.center(of: .water).y < water.center(of: .home).y)
        #expect(water.path(from: .water) != nil)
    }

    // MARK: - Flow diagrams

    private func node(_ id: String, _ value: Double) -> EnergySankey.Node {
        EnergySankey.Node(id: id, label: .name(id), value: value, tint: .other)
    }

    @Test func aDiagramFitsItsCard() throws {
        let sankey = EnergySankey(
            columns: [[node("grid", 10)], [node("oven", 7)] + (1 ... 6).map { node("small \($0)", 0.1) }],
            links: [EnergySankey.Link(source: "grid", target: "oven", value: 7)]
        )
        let size = CGSize(width: 800, height: 400)
        let layout = TVSankeyLayout(sankey, in: size)
        #expect(layout.nodes.count == 8)
        let ends = layout.nodes.map(\.label.maxY)
        #expect((ends.max() ?? 0) <= size.height + 0.5)
        #expect(layout.nodes.allSatisfy { $0.label.maxX <= size.width })
        // Nothing is on anything else.
        let column = layout.nodes.filter { $0.column == 1 }.map(\.label)
        for (above, under) in zip(column, column.dropFirst()) {
            #expect(above.maxY <= under.minY)
        }
        // As thick as the node it goes to, to scale with the one it comes from.
        let ribbon = try #require(layout.ribbons.first)
        let oven = try #require(layout.nodes.first { $0.node.id == "oven" })
        #expect(abs(ribbon.thickness - oven.frame.height) < 0.5)
        #expect(TVSankeyLayout(EnergySankey(columns: [], links: []), in: size).nodes.isEmpty)
    }

    /// Its flow would run through it like a line through a word.
    @Test func theNameOfALowNodeIsOverItsFlow() throws {
        let sankey = EnergySankey(
            columns: [[node("grid", 100), node("battery", 0.5)], [node("home", 100)]],
            links: [
                EnergySankey.Link(source: "grid", target: "home", value: 99.5),
                EnergySankey.Link(source: "battery", target: "home", value: 0.5),
            ]
        )
        let layout = TVSankeyLayout(sankey, in: CGSize(width: 800, height: 400))
        let battery = try #require(layout.nodes.first { $0.node.id == "battery" })
        #expect(battery.label.maxY <= battery.frame.minY)
        // Where the columns are narrow, there is still room for its name's two lines.
        let height = TVSankeyLayout.height(for: sankey, width: 400, atLeast: 0)
        let narrow = TVSankeyLayout(sankey, in: CGSize(width: 400, height: height))
        let low = try #require(narrow.nodes.first { $0.node.id == "battery" })
        #expect(low.label.maxY <= low.frame.minY)
        #expect(low.label.height >= 59.5)
        #expect((narrow.nodes.map(\.frame.maxY).max() ?? 0) <= height + 0.5)
    }

    @Test func aDiagramGrowsWithWhatIsInIt() {
        let few = EnergySankey(columns: [[node("a", 1)]], links: [])
        let many = EnergySankey(columns: [(0 ..< 20).map { node("\($0)", 1) }], links: [])
        #expect(TVSankeyLayout.height(for: few, width: 800, atLeast: 300) == 300)
        #expect(TVSankeyLayout.height(for: many, width: 800, atLeast: 300) > 800)
        // Two lines a name where there is no room for one.
        #expect(
            TVSankeyLayout.height(for: many, width: 200, atLeast: 300)
                > TVSankeyLayout.height(for: many, width: 800, atLeast: 300)
        )
    }
}
#endif
