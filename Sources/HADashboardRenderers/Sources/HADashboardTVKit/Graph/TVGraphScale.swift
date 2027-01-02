#if os(tvOS)
/// How far a graph's values reach.
enum TVGraphScale {
    /// The lowest and highest value drawn. Bars start at nothing; lines have a little room around them.
    static func domain(of plot: TVGraph.Plot) -> ClosedRange<Double> {
        let values = plot.series.flatMap { $0.points.map(\.value) + $0.bands.flatMap { [$0.low, $0.high] } }
        var low = values.min() ?? 0
        var high = values.max() ?? 1
        switch plot.kind {
        case .bars(_, isStacked: true), .areas:
            (low, high) = stacked(plot.series)
        case .bars:
            (low, high) = (min(low, 0), max(high, 0))
        case .steps, .lines:
            break
        case .flows:
            // The bands are piled up already, and the values in them are not where they are drawn.
            let drawn = plot.series.flatMap { series in
                series.bands.isEmpty ? series.points.map(\.value) : series.bands.flatMap { [$0.low, $0.high] }
            }
            (low, high) = (min(drawn.min() ?? 0, 0), max(drawn.max() ?? 0, 0))
        }
        // As high as it is drawn, piles included, and with no room around it yet.
        let drawn = (low: low, high: high)
        let room = (high - low) * headroom
        if high > low {
            low = low == 0 ? 0 : low - room
            high = high == 0 ? 0 : high + room
        } else {
            // One flat line, in the middle.
            (low, high) = (low - 1, high + 1)
        }
        let bounds = plot.bounds
        if let minimum = bounds.minimum {
            low = bounds.fitsValues && !values.isEmpty ? min(minimum, drawn.low) : minimum
        }
        if let maximum = bounds.maximum {
            high = bounds.fitsValues && !values.isEmpty ? max(maximum, drawn.high) : maximum
        }
        if usesLogarithm(plot) {
            // What the card sets stays, unless it has no place on the scale. Nothing, where bars start, has none.
            let lowest = values.filter { $0 > 0 }.min() ?? 1
            low = if let minimum = bounds.minimum, minimum > 0 {
                bounds.fitsValues ? min(minimum, lowest) : minimum
            } else {
                lowest
            }
        }
        return low < high ? low ... high : low ... (low + 1)
    }

    /// How many decimals it takes to tell the values on the scale apart.
    static func fractionDigits(of domain: ClosedRange<Double>) -> Int {
        switch domain.upperBound - domain.lowerBound {
        case ..<0.05: 3
        case ..<0.5: 2
        default: 1
        }
    }

    /// Whether the scale can be logarithmic: nothing at zero or under it has a place on one.
    static func usesLogarithm(_ plot: TVGraph.Plot) -> Bool {
        plot.bounds.isLogarithmic && plot.series.allSatisfy { $0.points.allSatisfy { $0.value > 0 } }
    }

    /// The heights the piles reach, above and under nothing.
    private static func stacked(_ series: [TVGraph.Series]) -> (Double, Double) {
        var above: [Double: Double] = [:]
        var under: [Double: Double] = [:]
        for point in series.flatMap(\.points) {
            let key = point.date.timeIntervalSinceReferenceDate
            if point.value >= 0 {
                above[key, default: 0] += point.value
            } else {
                under[key, default: 0] += point.value
            }
        }
        return (under.values.min() ?? 0, above.values.max() ?? 0)
    }

    private static let headroom = 0.08
}
#endif
