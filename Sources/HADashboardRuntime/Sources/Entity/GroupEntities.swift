import HAKit

/// Entities of one kind worked as one, as a button for every light of a room does: the
/// frontend's `common/entity/group_entities.ts` and `get_toggle_action.ts`.
public enum GroupEntities {
    /// The state the entities are in together (`computeGroupEntitiesState`): unavailable when all
    /// are, unknown when none is known, the first of opening, closing and open any cover is in
    /// (else closed), and for anything else on when any is.
    ///
    /// The first entity's domain stands for them all.
    public static func state(of entities: [HAEntity]) -> String {
        let unavailable = Domain.State.unavailable.rawValue
        let unknown = Domain.State.unknown.rawValue
        guard let first = entities.first, !entities.allSatisfy({ $0.state == unavailable }) else {
            return unavailable
        }
        guard entities.contains(where: { $0.state != unavailable && $0.state != unknown }) else {
            return unknown
        }
        if first.domain == Domain.cover.rawValue {
            let states: [Domain.State] = [.opening, .closing, .open]
            return states.first { state in entities.contains { $0.state == state.rawValue } }?.rawValue
                ?? Domain.State.closed.rawValue
        }
        return entities.contains { $0.state == Domain.State.on.rawValue }
            ? Domain.State.on.rawValue
            : Domain.State.off.rawValue
    }

    /// The action that toggles the entities together (`toggleGroupEntities`): what turns them
    /// off when they are on or open, else what turns them on; a cover on its way is stopped.
    public static func toggleService(for entities: [HAEntity]) -> (domain: String, service: String)? {
        guard let first = entities.first else {
            return nil
        }
        let state = state(of: entities)
        let isOn = state == Domain.State.on.rawValue || state == Domain.State.open.rawValue
        if first.domain == Domain.cover.rawValue,
           state == Domain.State.opening.rawValue || state == Domain.State.closing.rawValue {
            return (first.domain, Service.stopCover.rawValue)
        }
        return (first.domain, toggleService(domain: first.domain, isOn: !isOn).rawValue)
    }

    /// The action that turns an entity of a domain on or off (`getToggleAction`): most domains'
    /// `turn_on` and `turn_off`, and the few that are worked some other way.
    public static func toggleService(domain: String, isOn: Bool) -> Service {
        let special: (on: Service, off: Service?)? = switch Domain(rawValue: domain) {
        case .button, .inputButton: (.press, nil)
        case .cover: (.openCover, .closeCover)
        case .lock: (.unlock, .lock)
        case .scene: (.turnOn, nil)
        case .valve: (.openValve, .closeValve)
        default: nil
        }
        guard let special else {
            return isOn ? .turnOn : .turnOff
        }
        return isOn ? special.on : special.off ?? special.on
    }
}
