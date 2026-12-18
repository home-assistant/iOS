import Foundation
import HAKit

/// A valve's `valve-open-close` feature: a switch between open and closed, or, for a valve that
/// cannot tell which it is, a close, a stop and an open button, each it supports. The frontend's
/// `hui-valve-open-close-card-feature`.
public struct ValveOpenCloseFeature {
    private let entity: HAEntity
    private let valve: ValveRules

    public init(_ entity: HAEntity) {
        self.entity = entity
        self.valve = ValveRules(state: entity.state, attributes: entity.attributes.dictionary)
    }

    /// Whether the entity can show the feature: a valve that opens or closes.
    public static func supports(_ entity: HAEntity) -> Bool {
        let valve = ValveRules(state: entity.state, attributes: entity.attributes.dictionary)
        return entity.domain == Domain.valve.rawValue && (valve.supports(.open) || valve.supports(.close))
    }

    /// Buttons rather than a switch: the valve only assumes its state, or does not know it, so a
    /// switch would claim a position.
    public var drawsButtons: Bool {
        // `assumed_state` counts when it is anything truthy, as in the frontend.
        let assumed = entity.attributes.dictionary["assumed_state"]
        let isAssumed = (assumed as? Bool) ?? (assumed as? NSNumber).map { $0.doubleValue != 0 } ?? false
        return isAssumed || entity.state == Domain.State.unknown.rawValue
    }

    /// Whether the switch is on, and the open button filled: open, or on its way somewhere.
    public var isOpen: Bool {
        [CoverState.open, .opening, .closing].map(\.rawValue).contains(entity.state)
    }

    /// Whether the close button is filled.
    public var isClosed: Bool {
        entity.state == CoverState.closed.rawValue
    }

    public var isUnavailable: Bool {
        valve.isUnavailable
    }

    /// Whether a button is filled with the colour of the state it leads to.
    public func isActive(_ action: CoverAction) -> Bool {
        switch action {
        case .open: isOpen
        case .close: isClosed
        case .stop: false
        }
    }

    /// The buttons, by `CoverAction`: close, stop and open.
    public func buttons(strings: DashboardStrings) -> [FeatureCommandButton] {
        var buttons: [FeatureCommandButton] = []
        if valve.supports(.close) {
            buttons.append(FeatureCommandButton(
                id: CoverAction.close.rawValue, icon: .valveClosedIcon, label: strings.valveCloseLabel,
                service: .closeValve, isDisabled: !valve.canClose
            ))
        }
        if valve.supports(.stop) {
            buttons.append(FeatureCommandButton(
                id: CoverAction.stop.rawValue, icon: .stopIcon, label: strings.valveStopLabel,
                service: .stopValve, isDisabled: valve.isUnavailable
            ))
        }
        if valve.supports(.open) {
            buttons.append(FeatureCommandButton(
                id: CoverAction.open.rawValue, icon: .valveOpenIcon, label: strings.valveOpenLabel,
                service: .openValve, isDisabled: !valve.canOpen
            ))
        }
        return buttons
    }

    /// What the switch does when it is moved.
    public static func service(opening: Bool) -> Service {
        opening ? .openValve : .closeValve
    }
}
