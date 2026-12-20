import HAKit

/// The target a `target-humidity` feature sets and the range its slider covers: the frontend's
/// `hui-target-humidity-card-feature`.
public struct HumidifierTargetHumidity: Equatable, Sendable {
    /// Every target is a whole percentage.
    public static let step: Double = 1

    /// The target the humidifier is set to, if it says.
    public let value: Double?
    public let min: Double
    public let max: Double

    /// The target of an entity that can show the feature: any humidifier.
    public init?(_ entity: HAEntity) {
        guard entity.domain == Domain.humidifier.rawValue else {
            return nil
        }
        let attributes = DashboardEntityAttributes(entity)
        self.value = attributes.number("humidity")
        self.min = attributes.number("min_humidity") ?? 0
        self.max = attributes.number("max_humidity") ?? 100
    }

    /// What `humidifier.set_humidity` is sent with.
    public static func data(_ humidity: Double) -> [String: HADashboardValue] {
        ["humidity": .number(humidity)]
    }
}
