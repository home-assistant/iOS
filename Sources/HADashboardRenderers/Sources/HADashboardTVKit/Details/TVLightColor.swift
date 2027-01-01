#if os(tvOS)
/// The colours a light can be given from its details. A remote has no wheel to pick any other from.
enum TVLightColor: String, CaseIterable {
    case red
    case orange
    case yellow
    case green
    case teal
    case lightBlue = "light-blue"
    case blue
    case purple
    case pink

    /// Its place on the colour wheel, in degrees.
    var hue: Double {
        switch self {
        case .red: 0
        case .orange: 30
        case .yellow: 55
        case .green: 120
        case .teal: 175
        case .lightBlue: 200
        case .blue: 235
        case .purple: 275
        case .pink: 330
        }
    }

    /// How far from its hue a light may be and still be said to have the colour: lights round it.
    private static let tolerance = 8.0

    /// The colour a hue is, if it is one of these.
    init?(hue: Double) {
        let match = Self.allCases.first {
            let distance = abs($0.hue - hue).truncatingRemainder(dividingBy: 360)
            return min(distance, 360 - distance) <= Self.tolerance
        }
        guard let match else {
            return nil
        }
        self = match
    }
}
#endif
