#if os(tvOS)
import Foundation
@testable import HADashboardTVKit
import Testing

// swiftformat:disable hoistAwait hoistTry

@MainActor
struct TVGraphTests {
    private let start = Date(timeIntervalSince1970: 1_780_000_000)

    private func date(_ hours: Double) -> Date {
        start.addingTimeInterval(hours * 3600)
    }

    private func series(_ values: [(Double, Double)]) -> TVGraph.Series {
        TVGraph.Series(
            id: "a",
            name: "A",
            color: .blue,
            points: values.map { TVGraph.Point(date: date($0.0), value: $0.1) }
        )
    }

    private func plot(
        _ series: [TVGraph.Series],
        kind: TVGraph.Kind = .steps,
        bounds: TVGraph.Bounds = TVGraph.Bounds()
    ) -> TVGraph.Plot {
        TVGraph.Plot(id: "p", unit: nil, kind: kind, series: series, bounds: bounds)
    }

    // MARK: - Reading a moment

    @Test(arguments: [(1.0, 10.0), (1.9, 10), (2, 20), (9, 20)])
    func aReadingHoldsUntilTheNext(hour: Double, expected: Double) {
        #expect(series([(1, 10), (2, 20)]).value(at: date(hour), kind: .steps) == expected)
    }

    @Test func thereIsNoReadingBeforeTheFirst() {
        #expect(series([(1, 10)]).value(at: date(0.5), kind: .steps) == nil)
    }

    @Test(arguments: [(0.0, 10.0), (1.4, 10), (1.6, 20), (9, 20)])
    func aLineReadsItsNearestPoint(hour: Double, expected: Double) {
        #expect(series([(1, 10), (2, 20)]).value(at: date(hour), kind: .lines) == expected)
    }

    @Test func aTimelineSaysTheStateAtAMoment() {
        let timeline = TVGraph.Timeline(id: "a", name: "A", stretches: [
            .init(interval: DateInterval(start: date(0), end: date(2)), label: "Closed", color: .gray),
            .init(interval: DateInterval(start: date(2), end: date(3)), label: "Open", color: .orange),
        ])
        #expect(timeline.label(at: date(1)) == "Closed")
        #expect(timeline.label(at: date(2)) == "Open")
        #expect(timeline.label(at: date(-1)) == nil)
    }

    @Test func theMarkerStaysOnTheGraph() {
        let graph = TVGraph(interval: DateInterval(start: date(0), end: date(24)), plots: [], step: 900)
        #expect(graph.moment(date(24), movedBy: -1) == date(23.75))
        #expect(graph.moment(date(24), movedBy: 1) == date(24))
        #expect(graph.moment(date(0.1), movedBy: -1) == date(0))
    }

    @Test func barsAreDrawnWhole() {
        let card = HADashboardStatisticsGraphCard(value: [
            "entities": ["sensor.temperature"], "chart_type": "bar", "stat_types": ["change"],
        ])
        let points = [0.0, 24].map { hour in
            DashboardStatisticsPoint(start: date(hour), end: date(hour + 24), change: 5)
        }
        let graph = TVGraph.statistics(
            ["sensor.temperature": points],
            metadata: [:],
            of: card,
            types: [.change],
            period: .day,
            in: DateInterval(start: date(-3), end: date(30)),
            context: TVDashboardPreviewFixtures.context,
            theme: .dark
        )
        #expect(graph.interval == DateInterval(start: date(0), end: date(48)))
        // Reading starts in the middle of the last bar, and goes to the middle of the one before.
        #expect(graph.start == date(36))
        #expect(graph.moment(graph.start, movedBy: -1) == date(12))
        #expect(graph.plots.first?.series.first?.value(at: graph.start, kind: .steps) == 5)
    }

    /// The server says a state again whenever an attribute changes.
    @Test func aStateSaidTwiceIsOneStretch() {
        let history = ["lock.front_door": [(0.0, "locked"), (2, "locked"), (3, "unlocked")].map { hour, state in
            DashboardHistoryPoint(date: date(hour), state: state)
        }]
        let graph = TVGraph.history(
            history,
            of: HADashboardHistoryGraphCard(value: ["entities": ["lock.front_door"]]),
            in: DateInterval(start: date(0), end: date(4)),
            context: TVDashboardPreviewFixtures.context,
            theme: .dark
        )
        #expect(graph.timelines.first?.stretches.map(\.interval.duration) == [3 * 3600, 3600])
    }

    // MARK: - Scale

    @Test func linesHaveRoomAroundThem() {
        let domain = TVGraphScale.domain(of: plot([series([(0, 10), (1, 20)])]))
        #expect(domain.lowerBound < 10 && domain.lowerBound > 5)
        #expect(domain.upperBound > 20 && domain.upperBound < 25)
    }

    @Test func barsStartAtNothing() {
        let bars = plot([series([(0, 10), (1, 20)])], kind: .bars(.day, isStacked: false))
        #expect(TVGraphScale.domain(of: bars).lowerBound == 0)
    }

    @Test func aPileIsAsHighAsAllOfIt() {
        let bars = plot([series([(0, 10)]), series([(0, 30), (1, -5)])], kind: .bars(.day, isStacked: true))
        let domain = TVGraphScale.domain(of: bars)
        #expect(domain.upperBound >= 40)
        #expect(domain.lowerBound <= -5)
    }

    @Test func aFlatLineIsInTheMiddle() {
        #expect(TVGraphScale.domain(of: plot([series([(0, 7), (1, 7)])])) == 6 ... 8)
    }

    @Test func theCardsBoundsComeFirstUnlessTheyFitTheValues() {
        let line = [series([(0, 10), (1, 50)])]
        let strict = TVGraph.Bounds(minimum: 20, maximum: 40)
        let fitting = TVGraph.Bounds(minimum: 20, maximum: 40, fitsValues: true)
        #expect(TVGraphScale.domain(of: plot(line, bounds: strict)) == 20 ... 40)
        #expect(TVGraphScale.domain(of: plot(line, bounds: fitting)) == 10 ... 50)
    }

    @Test func aPileFitsWhatItIsAsHighAs() {
        let pile = plot(
            [series([(0, 30)]), series([(0, 30)])],
            kind: .bars(.day, isStacked: true),
            bounds: TVGraph.Bounds(maximum: 40, fitsValues: true)
        )
        #expect(TVGraphScale.domain(of: pile).upperBound == 60)
    }

    @Test func aLogarithmicScaleKeepsTheLowestTheCardSets() {
        let bounds = TVGraph.Bounds(minimum: 20, isLogarithmic: true)
        #expect(TVGraphScale.domain(of: plot([series([(0, 10), (1, 100)])], bounds: bounds)).lowerBound == 20)
        let fitting = TVGraph.Bounds(minimum: 20, fitsValues: true, isLogarithmic: true)
        let bars = plot([series([(0, 30), (1, 100)])], kind: .bars(.day, isStacked: false), bounds: fitting)
        #expect(TVGraphScale.domain(of: bars).lowerBound == 20)
    }

    /// February is not as long as the others.
    @Test func monthsAreReadFromMiddleToMiddle() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        func day(_ month: Int, _ day: Int) throws -> Date {
            try #require(calendar.date(from: DateComponents(year: 2026, month: month, day: day)))
        }
        let graph = try TVGraph(
            interval: DateInterval(start: day(1, 1), end: day(4, 1)),
            plots: [],
            step: 2_629_800,
            months: calendar
        )
        let march = try graph.moment(day(3, 20), movedBy: 0)
        #expect(try march == day(3, 1).addingTimeInterval(15.5 * 86400))
        #expect(try graph.moment(march, movedBy: -1) == day(2, 15))
        #expect(graph.moment(march, movedBy: 1) == march)
        #expect(try graph.moment(march, movedBy: -9) == day(1, 1).addingTimeInterval(15.5 * 86400))
    }

    @Test func aGraphWithNoLegendIsNamedAfterItsLines() {
        let graph = TVGraph(
            interval: DateInterval(start: date(0), end: date(24)),
            plots: [plot([series([(0, 1)])])],
            step: 900
        )
        #expect(graph.spokenNames == graph.plots.flatMap(\.series).map(\.name))
        #expect(!graph.spokenNames.isEmpty)
    }

    @Test func zeroHasNoPlaceOnALogarithmicScale() {
        let bounds = TVGraph.Bounds(isLogarithmic: true)
        #expect(TVGraphScale.usesLogarithm(plot([series([(0, 1), (1, 100)])], bounds: bounds)))
        #expect(!TVGraphScale.usesLogarithm(plot([series([(0, 0), (1, 100)])], bounds: bounds)))
    }
}
#endif
