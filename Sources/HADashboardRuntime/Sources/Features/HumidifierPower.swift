import HAKit

/// The two choices of a `humidifier-toggle` feature, by the states they lead to: the frontend's
/// `hui-humidifier-toggle-card-feature`.
public enum HumidifierPower: String, CaseIterable, Sendable {
    case off
    case on

    /// Whether the entity can show the feature: any humidifier.
    public static func supports(_ entity: HAEntity) -> Bool {
        entity.domain == Domain.humidifier.rawValue
    }

    public var icon: MaterialDesignIcons {
        switch self {
        case .off: .powerIcon
        case .on: .waterPercentIcon
        }
    }

    /// The action that leads to this state.
    public var service: Service {
        switch self {
        case .off: .turnOff
        case .on: .turnOn
        }
    }
}
