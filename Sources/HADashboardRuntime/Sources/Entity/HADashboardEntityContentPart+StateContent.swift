import HAEntityDisplay

public extension HADashboardEntityContentPart {
    /// The word the frontend's `state_content` has for this piece, which is what the rules for
    /// writing it are filed under. `nil` for a piece that is not about the entity: a fixed text.
    var stateContentKey: String? {
        switch self {
        case let .state(variant):
            variant ?? StateContentKey.state.rawValue
        case let .attribute(attribute):
            attribute
        case let .name(type):
            switch type {
            case .entity: StateContentKey.name.rawValue
            case .device: StateContentKey.deviceName.rawValue
            case .area: StateContentKey.areaName.rawValue
            case .floor: StateContentKey.floorName.rawValue
            case .unknown: nil
            }
        case .entityId:
            StateContentKey.entityId.rawValue
        case .text, .unknown:
            nil
        }
    }

    /// Whether the piece says something about the entity's state, as opposed to naming it.
    var isAboutState: Bool {
        switch self {
        case .state, .attribute: true
        default: false
        }
    }

    /// The piece a word of `state_content` stands for.
    init(stateContentWord word: String) {
        switch StateContentKey(rawValue: word) {
        case .state:
            self = .state(variant: nil)
        case .name:
            self = .name(.entity)
        case .deviceName:
            self = .name(.device)
        case .areaName:
            self = .name(.area)
        case .floorName:
            self = .name(.floor)
        case .entityId:
            self = .entityId
        case .lastChanged, .lastUpdated, .lastChangedLegacy, .lastUpdatedLegacy, .remainingTime, .installStatus:
            self = .state(variant: word)
        case .parentDeviceName, .lastTriggered, .timestamp, nil:
            self = .attribute(word)
        }
    }
}
