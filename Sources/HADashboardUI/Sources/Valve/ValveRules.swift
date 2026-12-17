import Foundation

/// What a valve can do and where it is, read from its state and attributes: the frontend's
/// helpers in `data/valve.ts`.
struct ValveRules {
    let state: String
    let attributes: [String: Any]

    /// The positions a valve that has saved none is offered as shortcuts:
    /// `DEFAULT_VALVE_FAVORITE_POSITIONS`.
    static let defaultFavoritePositions: [Double] = [0, 25, 75, 100]

    private var known: CoverState? {
        CoverState(rawValue: state)
    }

    var position: Double? {
        (attributes["current_position"] as? NSNumber)?.doubleValue
    }

    func supports(_ feature: ValveFeature) -> Bool {
        feature.isSupported(by: (attributes["supported_features"] as? NSNumber)?.intValue ?? 0)
    }

    var isUnavailable: Bool {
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

    var canOpen: Bool {
        !isUnavailable && (isAssumed || (!isFullyOpen && known != .opening))
    }

    var canClose: Bool {
        !isUnavailable && (isAssumed || (!isFullyClosed && known != .closing))
    }

    /// The valve has an open and a close and nothing else, so its details are one switch.
    var isOpenCloseOnly: Bool {
        supports(.open) && supports(.close) && !supports(.stop) && !supports(.setPosition)
    }

    var hasButtons: Bool {
        supports(.open) || supports(.close) || supports(.stop)
    }
}
