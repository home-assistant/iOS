import HAKit

/// The two choices of a `fan-oscillate` feature, by the names the frontend gives them: the
/// frontend's `hui-fan-oscillate-card-feature`.
public enum FanOscillation: String, CaseIterable, Sendable {
    case no
    case yes

    /// Whether the entity can show the feature: a fan that can oscillate.
    public static func supports(_ entity: HAEntity) -> Bool {
        entity.domain == Domain.fan.rawValue
            && FanFeature.oscillate.isSupported(by: DashboardEntityAttributes(entity).supportedFeatures)
    }

    /// What the fan is doing now: a fan that does not say is not oscillating.
    public init(_ entity: HAEntity) {
        self = DashboardEntityAttributes(entity).bool("oscillating") == true ? .yes : .no
    }

    public var isOscillating: Bool {
        self == .yes
    }

    public var icon: MaterialDesignIcons {
        isOscillating ? .arrowOscillatingIcon : .arrowOscillatingOffIcon
    }

    /// What `fan.oscillate` is sent with to choose this.
    public var data: [String: HADashboardValue] {
        ["oscillating": .bool(isOscillating)]
    }
}
