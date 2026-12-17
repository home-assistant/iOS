#if !os(watchOS)
import Foundation

/// The value axis of a chart: bounds a little wider than the readings, at round numbers, and a
/// mark at each round step between them.
///
/// Frontend counterpart: none of its own. The frontend's charts leave this to ECharts, whose
/// value scale does the same: about five steps, each 1, 2, 3 or 5 times a power of ten, and for
/// readings that never changed an axis from half the value to one and a half times it.
public struct HAValueAxis: Equatable {
    public let lowerBound: Double
    public let upperBound: Double
    public let step: Double

    /// - Parameter values: The readings the axis has to hold.
    public init(values: [Double], approximateSteps: Int = 5) {
        var low = values.min() ?? 0
        var high = values.max() ?? 1
        if low == high {
            if low == 0 {
                high = 1
            } else {
                // A flat line sits in the middle of an axis as wide as its value.
                let half = abs(low) / 2
                low -= half
                high += half
            }
        }
        let step = Self.roundStep((high - low) / Double(Swift.max(approximateSteps, 1)))
        self.step = step
        self.lowerBound = (low / step).rounded(.down) * step
        self.upperBound = (high / step).rounded(.up) * step
    }

    /// The values the axis marks, the bounds among them.
    public var marks: [Double] {
        guard step > 0 else { return [] }
        let count = Int(((upperBound - lowerBound) / step).rounded())
        return (0 ... Swift.max(count, 0)).map { lowerBound + Double($0) * step }
    }

    /// The round number nearest a rough step: ECharts' `nice`, rounding.
    static func roundStep(_ rough: Double) -> Double {
        guard rough > 0, rough.isFinite else { return 1 }
        let magnitude = pow(10, floor(log10(rough)))
        let fraction = rough / magnitude
        let round: Double
        if fraction < 1.5 {
            round = 1
        } else if fraction < 2.5 {
            round = 2
        } else if fraction < 4 {
            round = 3
        } else if fraction < 7 {
            round = 5
        } else {
            round = 10
        }
        return round * magnitude
    }
}
#endif
