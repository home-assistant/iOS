import Foundation

/// A condition that shows or hides a card, badge or section: the frontend's `Condition`.
public indirect enum LovelaceCondition: Equatable, Sendable {
    /// The entity's state, or one of its attributes, is (or is not) one of the values.
    case state(entity: String?, attribute: String?, state: [String]?, stateNot: [String]?)
    case numericState(entity: String?, attribute: String?, above: Double?, below: Double?)
    /// A CSS media query on the window, in practice a width range.
    case screen(mediaQuery: String?)
    /// How many columns the view has room for: one on a phone, more on a wide screen.
    case viewColumns(min: Int?, max: Int?)
    case user(ids: [String])
    case and([LovelaceCondition])
    case or([LovelaceCondition])
    case not([LovelaceCondition])
    /// A condition this parser does not evaluate (`time`, `location`). It never holds, which
    /// hides what it guards rather than showing it when it should not be.
    case unknown(String)

    init(value: LovelaceValue) {
        // A condition without `condition` is the conditional card's original state condition.
        switch value["condition"]?.stringValue ?? "state" {
        case "state":
            self = .state(
                entity: value["entity_id"]?.stringValue ?? value["entity"]?.stringValue,
                attribute: value["attribute"]?.stringValue,
                state: value["state"]?.stringArrayValue,
                stateNot: value["state_not"]?.stringArrayValue
            )
        case "numeric_state":
            self = .numericState(
                entity: value["entity_id"]?.stringValue ?? value["entity"]?.stringValue,
                attribute: value["attribute"]?.stringValue,
                above: value["above"]?.doubleValue,
                below: value["below"]?.doubleValue
            )
        case "screen":
            self = .screen(mediaQuery: value["media_query"]?.stringValue)
        case "view_columns":
            self = .viewColumns(min: value["min"]?.intValue, max: value["max"]?.intValue)
        case "user":
            self = .user(ids: value["users"]?.stringArrayValue ?? [])
        case "and":
            self = .and(Self.list(from: value["conditions"]))
        case "or":
            self = .or(Self.list(from: value["conditions"]))
        case "not":
            self = .not(Self.list(from: value["conditions"]))
        case let other:
            self = .unknown(other)
        }
    }

    static func list(from value: LovelaceValue?) -> [LovelaceCondition] {
        (value?.arrayValue ?? []).map(LovelaceCondition.init(value:))
    }
}
