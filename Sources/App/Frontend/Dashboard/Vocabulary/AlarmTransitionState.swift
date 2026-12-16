import Foundation

/// The states an alarm passes through on its way into a mode or off: all that is left to do
/// while in one is to disarm.
enum AlarmTransitionState: String, CaseIterable {
    case triggered
    case arming
    case pending

    /// Whether a state, as the server sends it, is one of them.
    static func contains(_ state: String?) -> Bool {
        state.flatMap(AlarmTransitionState.init(rawValue:)) != nil
    }
}
