#if os(tvOS)
import SwiftUI

/// What a graph draws: lines, bars and bands of states over one stretch of time. Every graph card
/// makes one of these of what the server answers, so that they are all drawn and read the same way.
struct TVGraph {
    struct Point: Equatable {
        let date: Date
        let value: Double
    }

    /// What lies between the lowest and the highest of a period, filled behind its line.
    struct Band: Equatable {
        let date: Date
        let low: Double
        let high: Double
    }

    struct Series: Identifiable {
        let id: String
        let name: String
        let color: Color
        /// Oldest first.
        let points: [Point]
        var bands: [Band] = []
    }

    enum Kind: Equatable {
        /// A reading holds until the next one.
        case steps
        case lines
        /// Lines one on the other, each filled down to the one under it.
        case areas
        /// Bands one on the other, over and under nothing, with lines over them: a series with bands is drawn
        /// as those, and one without as a line.
        case flows
        /// One bar for each period of a length.
        case bars(Calendar.Component, isStacked: Bool)

        /// Whether a value holds from its point on, rather than at it.
        var holds: Bool {
            switch self {
            case .steps, .bars: true
            case .lines, .areas, .flows: false
            }
        }
    }

    /// How far the values reach, as a card's configuration sets it.
    struct Bounds: Equatable {
        var minimum: Double?
        var maximum: Double?
        /// Whether the bounds give way to a value outside them.
        var fitsValues = false
        var isLogarithmic = false
    }

    struct LegendItem: Identifiable {
        let id: String
        let name: String
        let color: Color
        var value: String?
    }

    /// The lines or bars that share a unit.
    struct Plot: Identifiable {
        let id: String
        let unit: String?
        let kind: Kind
        let series: [Series]
        var bounds = Bounds()
        var legend: [LegendItem] = []
        /// How many decimals a value that is read has, at most.
        var fractionDigits = 1
    }

    /// The states an entity went through, as a band.
    struct Timeline: Identifiable {
        struct Stretch: Equatable {
            let interval: DateInterval
            let label: String
            let color: Color
        }

        let id: String
        let name: String
        let stretches: [Stretch]
    }

    let interval: DateInterval
    let plots: [Plot]
    var timelines: [Timeline] = []
    /// How far one press of the remote goes, reading the graph.
    let step: TimeInterval
    /// The moment read before the remote has moved. `nil` for the end.
    var latest: Date?
    /// For a graph with a bar for each month, which are not all as long: the calendar they are of. A press
    /// then goes from the middle of one to the middle of the next.
    var months: Calendar?

    /// Where reading starts.
    var start: Date {
        latest ?? interval.end
    }

    /// What tells the graph from another to someone who does not see it: the legend with what it says, or
    /// the names of what is drawn.
    var spokenNames: [String] {
        let legend = plots.flatMap(\.legend).map { [$0.name, $0.value].compactMap { $0 }.joined(separator: " ") }
        let lines = legend.isEmpty ? plots.flatMap(\.series).map(\.name) : legend
        return lines + timelines.map { timeline in
            [timeline.name, timeline.stretches.last?.label].compactMap { $0 }.joined(separator: " ")
        }
    }

    var isEmpty: Bool {
        plots.allSatisfy { $0.series.allSatisfy(\.points.isEmpty) } && timelines.allSatisfy(\.stretches.isEmpty)
    }

    /// A moment moved by a number of presses, kept on the graph.
    func moment(_ date: Date, movedBy steps: Int) -> Date {
        if let months, let month = months.dateInterval(of: .month, for: date)?.start,
           let moved = months.date(byAdding: .month, value: steps, to: month),
           let last = months.date(byAdding: .month, value: -1, to: interval.end),
           let bar = months.dateInterval(of: .month, for: min(max(moved, interval.start), last)) {
            return bar.start.addingTimeInterval(bar.duration / 2)
        }
        return min(max(date.addingTimeInterval(Double(steps) * step), interval.start), interval.end)
    }
}

extension TVGraph.Series {
    /// What the series says of a moment: the value that held then, or the nearest one of a line that
    /// goes from one to the next. `nil` before its first.
    func value(at date: Date, kind: TVGraph.Kind) -> Double? {
        let next = points.partitioningIndex { $0.date > date }
        guard next > 0 else {
            return kind.holds ? nil : points.first?.value
        }
        let before = points[next - 1]
        guard !kind.holds, next < points.count else {
            return before.value
        }
        let after = points[next]
        return date.timeIntervalSince(before.date) <= after.date.timeIntervalSince(date) ? before.value : after.value
    }
}

extension TVGraph.Timeline {
    func label(at date: Date) -> String? {
        stretches.last { $0.interval.start <= date }?.label
    }
}

private extension Array {
    /// The first index whose element satisfies a condition that no element before it does.
    func partitioningIndex(where isAfter: (Element) -> Bool) -> Int {
        var low = 0, high = count
        while low < high {
            let middle = (low + high) / 2
            if isAfter(self[middle]) {
                high = middle
            } else {
                low = middle + 1
            }
        }
        return low
    }
}
#endif
