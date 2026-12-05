#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation

/// Where a phone call stands, as reported by the phone call sensor.
public enum PhoneCallState: String, Equatable {
    case idle
    /// An incoming call that has not been answered yet.
    case ringing
    /// An outgoing call that has not been answered yet.
    case dialing
    case active
    case onHold = "on_hold"
    /// A call that ended; CallKit keeps reporting it for a moment.
    case ended

    public init(hasEnded: Bool, hasConnected: Bool, isOutgoing: Bool, isOnHold: Bool) {
        if hasEnded {
            self = .ended
        } else if isOnHold {
            self = .onHold
        } else if hasConnected {
            self = .active
        } else {
            self = isOutgoing ? .dialing : .ringing
        }
    }

    /// The state to report for a set of calls at once: the one an automation most likely cares
    /// about, so a second call ringing while the first is on hold still reads as ringing.
    public static func reported(for calls: [PhoneCallState]) -> PhoneCallState {
        let priority: [PhoneCallState] = [.active, .ringing, .dialing, .onHold]
        return priority.first(where: calls.contains) ?? .idle
    }
}
#endif
