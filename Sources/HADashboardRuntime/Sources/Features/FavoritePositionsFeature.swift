import HAKit

/// A row of the positions a cover or a valve is often sent to, one of them picked when the entity
/// is there: the frontend's `HuiNumericFavoriteCardFeatureBase` and the
/// `cover-position-favorite`, `cover-tilt-favorite` and `valve-position-favorite` features built
/// on it.
///
/// The positions are the ones saved in the entity's settings, which its details edit, or the ones
/// every cover and valve starts with.
public struct FavoritePositionsFeature: Equatable, Sendable {
    public let domain: Domain
    /// The attribute that says where the entity is.
    public let attribute: String
    public let service: Service
    /// The name the action sends the position under.
    public let dataKey: String
    /// Whether it is the slats of a cover that are turned.
    public let isTilt: Bool
    /// Where the entity's settings keep the positions, under its domain's options.
    private let optionsKey: String
    private let requiredFeature: Int
    private let defaults: [Double]

    /// `OPTION_MIN_WIDTH`: how narrow a position can be drawn, which decides how many fit.
    public static let minimumOptionWidth: Double = 30

    /// The feature of a kind, for the kinds that pick a favourite position.
    public init?(kind: HADashboardCardFeatureKind) {
        switch kind {
        case .coverPositionFavorite:
            self.init(
                .cover, "current_position", .setCoverPosition, "position",
                optionsKey: "favorite_positions", feature: CoverFeature.setPosition.rawValue,
                defaults: CoverRules.defaultFavoritePositions, isTilt: false
            )
        case .coverTiltFavorite:
            self.init(
                .cover, "current_tilt_position", .setCoverTiltPosition, "tilt_position",
                optionsKey: "favorite_tilt_positions", feature: CoverFeature.setTiltPosition.rawValue,
                defaults: CoverRules.defaultFavoritePositions, isTilt: true
            )
        case .valvePositionFavorite:
            self.init(
                .valve, "current_position", .setValvePosition, "position",
                optionsKey: "favorite_positions", feature: ValveFeature.setPosition.rawValue,
                defaults: ValveRules.defaultFavoritePositions, isTilt: false
            )
        default:
            return nil
        }
    }

    // swiftlint:disable:next function_parameter_count
    private init(
        _ domain: Domain,
        _ attribute: String,
        _ service: Service,
        _ dataKey: String,
        optionsKey: String,
        feature: Int,
        defaults: [Double],
        isTilt: Bool
    ) {
        self.domain = domain
        self.attribute = attribute
        self.service = service
        self.dataKey = dataKey
        self.optionsKey = optionsKey
        self.requiredFeature = feature
        self.defaults = defaults
        self.isTilt = isTilt
    }

    /// Whether the entity can show the feature: one of the domain that can be sent to a position.
    public func supports(_ entity: HAEntity) -> Bool {
        entity.domain == domain.rawValue && DashboardEntityAttributes(entity).supports(requiredFeature)
    }

    /// The positions to offer, from the entity's entry in the entity registry: the ones saved in
    /// it, or the defaults when it saves none or could not be read. An entry that saves an empty
    /// list offers none, and the feature is not drawn.
    public func positions(settings: HADashboardValue?) -> [Double] {
        let saved = settings?["options"]?[domain.rawValue]?[optionsKey]?.arrayValue
        return Self.normalized(saved?.map { $0.doubleValue ?? .nan } ?? defaults)
    }

    /// `normalizeFavoritePositions`: numbers only, each within 0 and 100, the first of each kept.
    public static func normalized(_ positions: [Double]) -> [Double] {
        var normalized: [Double] = []
        for position in positions where !position.isNaN {
            let clamped = min(max(position, 0), 100)
            if !normalized.contains(clamped) {
                normalized.append(clamped)
            }
        }
        return normalized
    }

    /// How many positions fit in a row of a width: one, or one for each `minimumOptionWidth`.
    public static func visibleCount(width: Double) -> Int {
        max(1, Int((width / minimumOptionWidth).rounded(.down)))
    }

    /// Where the entity is, the position that shows as picked. `nil` when it does not say.
    public func value(of entity: HAEntity) -> Double? {
        DashboardEntityAttributes(entity).number(attribute)
    }

    public func isDisabled(_ entity: HAEntity) -> Bool {
        entity.state == Domain.State.unavailable.rawValue
    }

    /// How a position is written on its button: `25%`.
    public static func text(_ position: Double) -> String {
        "\(id(position))%"
    }

    /// How a position is told apart from the others: `25`, or `12.5`.
    public static func id(_ position: Double) -> String {
        position.rounded() == position ? String(Int(position)) : String(position)
    }

    /// What the action that sends the entity to a position is sent with, besides the entity.
    public func data(for position: Double) -> [String: HADashboardValue] {
        [dataKey: .number(position)]
    }
}
