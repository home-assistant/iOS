import HAKit

/// How full a `bar-gauge` feature's bar is and which colour it takes: the frontend's
/// `hui-bar-gauge-card-feature`.
public struct BarGauge: Equatable, Sendable {
    /// Where the bar starts and ends when the feature does not say.
    public static let defaultRange = 0.0 ... 100.0

    /// How much of the bar is filled, from 0 to 1.
    public let fraction: Double
    /// The colour the feature's segments give the value, by the name they give it; `nil` for the
    /// tile's own colour.
    public let colorName: String?

    /// Whether the entity can show the feature: a sensor whose state is a number, as one with a
    /// unit or a state class is (`isNumericFromAttributes`).
    public static func supports(_ entity: HAEntity) -> Bool {
        let attributes = DashboardEntityAttributes(entity)
        return entity.domain == Domain.sensor.rawValue
            && (
                attributes.string("unit_of_measurement")?.isEmpty == false
                    || attributes.string("state_class")?.isEmpty == false
            )
    }

    /// The bar for the entity's state, or `nil` when the state is not a number or the range is
    /// empty, which draws nothing.
    ///
    /// - Parameter segments: the colours by where each starts, the feature's `segments` or its
    ///   `severity` read into the same form.
    public init?(_ entity: HAEntity, min: Double?, max: Double?, segments: [HADashboardGaugeSegment]) {
        let low = min ?? Self.defaultRange.lowerBound
        let high = max ?? Self.defaultRange.upperBound
        guard let value = Double(entity.state), !value.isNaN, low < high else {
            return nil
        }
        self.fraction = Swift.min(Swift.max((value - low) / (high - low), 0), 1)
        // The colour of the last segment the value has reached.
        self.colorName = segments.sorted { $0.from < $1.from }.last { value >= $0.from }?.color
    }
}
