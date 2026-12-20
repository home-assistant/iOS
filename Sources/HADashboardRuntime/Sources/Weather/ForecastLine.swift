/// The line of an hourly temperature forecast, in the graph's own terms: the frontend's
/// `coordinates` for `hui-graph-base`, as fractions of the graph rather than points.
public struct ForecastLine: Equatable, Sendable {
    /// A reading's place: `x` from 0 at the leading edge to 1 at the trailing one, `y` from 0 at
    /// the top to 1 at the bottom.
    public struct Point: Equatable, Sendable {
        public let x: Double
        public let y: Double

        public init(x: Double, y: Double) {
            self.x = x
            self.y = y
        }
    }

    public let points: [Point]
    /// How far down the area under the line is filled to, as a fraction of the graph: its bottom,
    /// or zero degrees when the line goes below it.
    public let baseline: Double
    /// The colours the line and the area under it are painted in from the top of the graph to
    /// its bottom, as `#rrggbb`.
    public let colors: [String]

    public init(points: [Point], baseline: Double, colors: [String]) {
        self.points = points
        self.baseline = baseline
        self.colors = colors
    }
}
