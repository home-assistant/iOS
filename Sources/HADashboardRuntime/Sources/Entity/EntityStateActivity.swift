/// Whether an entity counts as active in the state it is in: the frontend's `stateActive`
/// (`common/entity/state_active.ts`).
///
/// A card is drawn as active or at rest by this alone, and its colour starts from it.
public enum EntityStateActivity {
    public static func isActive(entityId: String, state: String) -> Bool {
        let domain = Domain(entityId: entityId)
        let known = EntityActivityState(rawValue: state)

        // A domain whose state is when something last happened is active whenever it can be read.
        if let domain, domain.stateIsTimestamp {
            return known != .unavailable
        }
        if known == .unavailable || known == .unknown {
            return false
        }
        // An alert that is off was acknowledged, and is still going.
        if known == .off, domain != .alert {
            return false
        }

        switch domain {
        case .alarmControlPanel:
            return known != .disarmed
        case .alert:
            return known != .idle
        case .cover, .valve:
            return known != .closed
        case .deviceTracker, .person:
            return known != .notHome
        case .lawnMower, .vacuum:
            return !isOne(known, of: [.docked, .paused, .idle])
        case .lock:
            return known != .locked
        case .mediaPlayer:
            return known != .standby
        case .plant:
            return known == .problem
        case .group:
            return isOne(known, of: [.on, .home, .open, .locked, .problem])
        case .timer:
            return known == .active
        case .timerList:
            return known != .noTimers
        case .camera:
            return isOne(known, of: [.streaming, .recording])
        default:
            return true
        }
    }

    private static func isOne(_ state: EntityActivityState?, of states: Set<EntityActivityState>) -> Bool {
        state.map(states.contains) ?? false
    }
}
