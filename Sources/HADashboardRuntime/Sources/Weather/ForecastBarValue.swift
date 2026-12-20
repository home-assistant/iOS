/// One bar of a forecast feature's graph, in the graph's own terms: where it sits and how far up
/// it reaches, each as a fraction of the graph.
public struct ForecastBarValue: Equatable, Sendable {
    /// Which of the graph's slots the bar stands in: a day, half a day or an hour.
    public let slot: Int
    /// Where the bar starts and ends, from 0 at the bottom of the graph to 1 at its top. A bar of
    /// precipitation always starts at 0; one whose end is 0 too had none, and is a dot.
    public let low: Double
    public let high: Double
    /// The colours the bar is painted in from its top to its bottom, as `#rrggbb`. Empty for the
    /// colour of the whole graph.
    public let colors: [String]

    public init(slot: Int, low: Double, high: Double, colors: [String] = []) {
        self.slot = slot
        self.low = low
        self.high = high
        self.colors = colors
    }
}
