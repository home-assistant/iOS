import Foundation

/// What a cover can do and where it is, read from its state and attributes: the frontend's
/// helpers in `data/cover.ts`.
public struct CoverRules {
    public let state: String
    public let attributes: [String: Any]

    public init(state: String, attributes: [String: Any]) {
        self.state = state
        self.attributes = attributes
    }

    /// The positions a cover that has saved none is offered as shortcuts:
    /// `DEFAULT_COVER_FAVORITE_POSITIONS`.
    public static let defaultFavoritePositions: [Double] = [0, 25, 75, 100]

    private var features: Int {
        (attributes["supported_features"] as? NSNumber)?.intValue ?? 0
    }

    private var known: CoverState? {
        CoverState(rawValue: state)
    }

    private func number(_ attribute: String) -> Double? {
        (attributes[attribute] as? NSNumber)?.doubleValue
    }

    public func supports(_ feature: CoverFeature) -> Bool {
        feature.isSupported(by: features)
    }

    public var deviceClass: String? {
        attributes["device_class"] as? String
    }

    public var isAssumed: Bool {
        attributes["assumed_state"] as? Bool == true
    }

    public var isUnavailable: Bool {
        known == .unavailable
    }

    // MARK: - What it has

    public var hasPositionControls: Bool {
        supports(.open) || supports(.close) || supports(.stop) || supports(.setPosition)
    }

    public var hasTiltControls: Bool {
        supports(.openTilt) || supports(.closeTilt) || supports(.stopTilt) || supports(.setTiltPosition)
    }

    /// What the drawing controls when the details open: the tilt, for a cover that has nothing
    /// else. `defaultCoverMode`.
    public var defaultMode: CoverControlMode {
        hasTiltControls && !hasPositionControls ? .tilt : .position
    }

    /// Whether the cover can be sent to a value of what is controlled: `coverSupportsSetValue`.
    public func canSetValue(_ mode: CoverControlMode) -> Bool {
        supports(mode == .tilt ? .setTiltPosition : .setPosition)
    }

    /// The attribute that says where the cover is in what is controlled: `coverModeAttribute`.
    public static func attribute(for mode: CoverControlMode) -> String {
        mode == .tilt ? "current_tilt_position" : "current_position"
    }

    // MARK: - Where it is

    /// For a cover that reports no value, the open or closed state tells where it is.
    private var valueFromState: Double? {
        switch known {
        case .unknown, .unavailable: nil
        case .closed, .opening: 0
        default: 100
        }
    }

    /// Where the cover is in what is controlled, from 0 to 100, or `nil` when it does not say:
    /// `coverCurrentValue`.
    public func currentValue(_ mode: CoverControlMode) -> Double? {
        if mode == .tilt {
            let tilt = number("current_tilt_position")
            // The state only describes the slats when the cover cannot move up or down.
            if tilt != nil || supports(.setTiltPosition) || hasPositionControls {
                return tilt
            }
            return valueFromState
        }
        let position = number("current_position")
        if position != nil || supports(.setPosition) {
            return position
        }
        return valueFromState
    }

    public var openTiltPosition: Double {
        number("open_tilt_position") ?? 100
    }

    public var closedTiltPositions: [Double] {
        (attributes["closed_tilt_positions"] as? [NSNumber])?.map(\.doubleValue) ?? [0]
    }

    /// The angle of the slats at a tilt, from -90 to 90 with 0 open: `coverTiltAngle`.
    public func tiltAngle(_ tilt: Double) -> Double {
        if let start = number("tilt_start_angle"), let end = number("tilt_end_angle") {
            return start + (end - start) * tilt / 100
        }
        let open = openTiltPosition
        if tilt <= open {
            return open == 0 ? 0 : -90 * (open - tilt) / open
        }
        return 90 * (tilt - open) / (100 - open)
    }

    /// How open the slats are at a tilt, from 0 to 100: `coverTiltOpenness`.
    public func tiltOpenness(_ tilt: Double) -> Double {
        100 * (1 - min(1, abs(tiltAngle(tilt)) / 90))
    }

    public var isOpening: Bool {
        known == .opening
    }

    public var isClosing: Bool {
        known == .closing
    }

    public var isMoving: Bool {
        isOpening || isClosing
    }

    // MARK: - What can be asked of it now

    private var isFullyOpen: Bool {
        number("current_position") == 100
    }

    private var isFullyClosed: Bool {
        if let position = number("current_position") {
            return position == 0
        }
        return known == .closed
    }

    private var isFullyOpenTilt: Bool {
        number("current_tilt_position") == openTiltPosition
    }

    private var isFullyClosedTilt: Bool {
        number("current_tilt_position").map(closedTiltPositions.contains) ?? false
    }

    /// Whether a button does anything right now: the frontend's `canOpen`, `canClose`, `canStop`
    /// and their tilt versions. A cover that only assumes where it is can always be asked.
    public func canPerform(_ action: CoverAction, mode: CoverControlMode) -> Bool {
        guard !isUnavailable else {
            return false
        }
        switch (mode, action) {
        case (_, .stop):
            return true
        case (.position, .open):
            return isAssumed || (!isFullyOpen && !isOpening)
        case (.position, .close):
            return isAssumed || (!isFullyClosed && !isClosing)
        case (.tilt, .open):
            return isAssumed || !isFullyOpenTilt
        case (.tilt, .close):
            return isAssumed || !isFullyClosedTilt
        }
    }

    /// The feature a button needs.
    public static func feature(for action: CoverAction, mode: CoverControlMode) -> CoverFeature {
        switch (mode, action) {
        case (.position, .open): .open
        case (.position, .close): .close
        case (.position, .stop): .stop
        case (.tilt, .open): .openTilt
        case (.tilt, .close): .closeTilt
        case (.tilt, .stop): .stopTilt
        }
    }

    /// The action a button performs: `coverCommandService`.
    public static func service(for action: CoverAction, mode: CoverControlMode) -> Service {
        switch (mode, action) {
        case (.position, .open): .openCover
        case (.position, .close): .closeCover
        case (.position, .stop): .stopCover
        case (.tilt, .open): .openCoverTilt
        case (.tilt, .close): .closeCoverTilt
        case (.tilt, .stop): .stopCoverTilt
        }
    }

    /// Where an open or a close takes the cover, for what is shown while it is on its way.
    public func endValue(of action: CoverAction, mode: CoverControlMode) -> Double? {
        switch (mode, action) {
        case (_, .stop): nil
        case (.tilt, .open): openTiltPosition
        case (.tilt, .close): closedTiltPositions.first ?? 0
        case (.position, .open): 100
        case (.position, .close): 0
        }
    }
}
