#if !os(watchOS)
import SwiftUI

/// One bar of an ``HAForecastGraph``: a day's range of temperatures, or how much it rains in a
/// day or an hour.
public struct HAForecastBar: Identifiable, Equatable {
    /// Which of the graph's slots the bar stands in. Also what tells the bars apart.
    public let slot: Int
    /// Where the bar starts and ends, from 0 at the bottom of the graph to 1 at its top. A bar of
    /// an amount starts at 0, and one that ends there too is drawn as a dot.
    public let low: Double
    public let high: Double
    /// The colours from the bar's top to its bottom; empty for the graph's colour.
    public let colors: [Color]

    public init(slot: Int, low: Double = 0, high: Double, colors: [Color] = []) {
        self.slot = slot
        self.low = low
        self.high = high
        self.colors = colors
    }

    public var id: Int {
        slot
    }
}
#endif
