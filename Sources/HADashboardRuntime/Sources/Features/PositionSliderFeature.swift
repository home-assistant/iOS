import HAKit

/// A slider that sends a cover or a valve to a position: the frontend's
/// `hui-cover-position-card-feature`, `hui-cover-tilt-position-card-feature` and
/// `hui-valve-position-card-feature`.
///
/// It says which entities can show it, where its handle is, and the action that moves the entity.
/// Drawing it is the renderer's: a position fills the track from its start with a grip on the
/// bar, and a tilt rides a cursor over slats.
public struct PositionSliderFeature: Equatable, Sendable {
    public let domain: Domain
    /// The attribute that says where the entity is.
    public let attribute: String
    public let service: Service
    /// The name the action sends the position under.
    public let dataKey: String
    /// Whether it is the slats of a cover that are turned, rather than the cover or valve moved.
    public let isTilt: Bool
    private let requiredFeature: Int

    /// The feature of a kind, for the kinds that are a position slider.
    public init?(kind: HADashboardCardFeatureKind) {
        switch kind {
        case .coverPosition:
            self.init(
                .cover, "current_position", .setCoverPosition, "position",
                feature: CoverFeature.setPosition.rawValue, isTilt: false
            )
        case .coverTiltPosition:
            self.init(
                .cover, "current_tilt_position", .setCoverTiltPosition, "tilt_position",
                feature: CoverFeature.setTiltPosition.rawValue, isTilt: true
            )
        case .valvePosition:
            self.init(
                .valve, "current_position", .setValvePosition, "position",
                feature: ValveFeature.setPosition.rawValue, isTilt: false
            )
        default:
            return nil
        }
    }

    private init(
        _ domain: Domain,
        _ attribute: String,
        _ service: Service,
        _ dataKey: String,
        feature: Int,
        isTilt: Bool
    ) {
        self.domain = domain
        self.attribute = attribute
        self.service = service
        self.dataKey = dataKey
        self.requiredFeature = feature
        self.isTilt = isTilt
    }

    /// Whether the entity can show the feature: one of the domain that can be sent to a position.
    public func supports(_ entity: HAEntity) -> Bool {
        entity.domain == domain.rawValue && DashboardEntityAttributes(entity).supports(requiredFeature)
    }

    /// Where the handle is, from 0 to 100, rounded. A cover or valve that is closed is at 0
    /// whatever it says; the slats of a cover are where they say they are.
    public func value(of entity: HAEntity) -> Double {
        let isActive = isTilt || EntityStateActivity.isActive(entityId: entity.entityId, state: entity.state)
        let position = isActive ? DashboardEntityAttributes(entity).number(attribute) ?? 0 : 0
        return max(position.rounded(), 0)
    }

    public func isDisabled(_ entity: HAEntity) -> Bool {
        entity.state == Domain.State.unavailable.rawValue
    }

    /// What the action that moves the entity is sent with, besides the entity.
    public func data(for value: Double) -> [String: HADashboardValue] {
        [dataKey: .number(value)]
    }
}
