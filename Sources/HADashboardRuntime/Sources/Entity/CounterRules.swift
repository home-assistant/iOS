import Foundation

/// What can be done to a counter from where it stands: the frontend's `more-info-counter`.
public enum CounterRules {
    public static func canIncrement(state: String, attributes: [String: Any]) -> Bool {
        canMove(state: state, towards: attributes["maximum"])
    }

    public static func canDecrement(state: String, attributes: [String: Any]) -> Bool {
        canMove(state: state, towards: attributes["minimum"])
    }

    /// A counter moves unless it cannot be reached or is at the end it is moved towards.
    private static func canMove(state: String, towards end: Any?) -> Bool {
        guard EntityActivityState(rawValue: state) != .unavailable else {
            return false
        }
        guard let end = (end as? NSNumber)?.doubleValue, let value = Double(state) else {
            return true
        }
        return value != end
    }
}
