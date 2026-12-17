/// One of the sixteen directions the wind is said to come from, clockwise from north.
public enum CardinalDirection: String, CaseIterable {
    case n, nne, ne, ene, e, ese, se, sse, s, ssw, sw, wsw, w, wnw, nw, nnw

    /// The direction a bearing in degrees is nearest to: the frontend's `getWindBearingText`.
    public init?(bearing: Double) {
        guard bearing.isFinite else { return nil }
        let index = Int((bearing + 11.25) / 22.5) % 16
        self = Self.allCases[(index + 16) % 16]
    }

    /// The direction as the frontend writes it without a translation: `NNE`.
    public var letters: String {
        rawValue.uppercased()
    }
}
