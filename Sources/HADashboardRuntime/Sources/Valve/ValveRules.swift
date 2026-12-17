import Foundation

/// What a valve can do and where it is, read from its state and attributes: the frontend's
/// helpers in `data/valve.ts`.
public struct ValveRules {
    public let state: String
    public let attributes: [String: Any]

    public init(state: String, attributes: [String: Any]) {
        self.state = state
        self.attributes = attributes
    }

    /// The positions a valve that has saved none is offered as shortcuts:
    /// `DEFAULT_VALVE_FAVORITE_POSITIONS`.
    public static let defaultFavoritePositions: [Double] = [0, 25, 75, 100]

    private var known: CoverState? {
        CoverState(rawValue: state)
    }

    public var position: Double? {
        (attributes["current_position"] as? NSNumber)?.doubleValue
    }

    public func supports(_ feature: ValveFeature) -> Bool {
        feature.isSupported(by: (attributes["supported_features"] as? NSNumber)?.intValue ?? 0)
    }

    public var isUnavailable: Bool {
        known == .unavailable
    }

    private var isAssumed: Bool {
        attributes["assumed_state"] as? Bool == true
    }

    private var isFullyOpen: Bool {
        position.map { $0 == 100 } ?? (known == .open)
    }

    private var isFullyClosed: Bool {
        position.map { $0 == 0 } ?? (known == .closed)
    }

    public var canOpen: Bool {
        !isUnavailable && (isAssumed || (!isFullyOpen && known != .opening))
    }

    public var canClose: Bool {
        !isUnavailable && (isAssumed || (!isFullyClosed && known != .closing))
    }

    /// The valve has an open and a close and nothing else, so its details are one switch.
    public var isOpenCloseOnly: Bool {
        supports(.open) && supports(.close) && !supports(.stop) && !supports(.setPosition)
    }

    public var hasButtons: Bool {
        supports(.open) || supports(.close) || supports(.stop)
    }
}
