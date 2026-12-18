/// What kind of thing caused an entry of the logbook: the frontend's `LogbookCauseType`.
public enum LogbookCauseKind: String, CaseIterable, Sendable {
    case user
    case automation
    case script
    /// Another entity changing state.
    case state
    case integration
    /// A time or time-pattern trigger.
    case scheduled
    /// Home Assistant starting or stopping.
    case homeassistant

    /// The icon that stands for a cause of this kind where it is not a person: the frontend's
    /// `renderLogbookCauseIcon`. `nil` for a user, who is drawn by their initials, and for an
    /// integration, which has its domain's icon.
    public var icon: MaterialDesignIcons? {
        switch self {
        case .user, .integration: nil
        case .automation: .robotIcon
        case .script: .scriptTextIcon
        case .state: .stateMachineIcon
        case .scheduled: .clockOutlineIcon
        case .homeassistant: .homeAssistantIcon
        }
    }
}
