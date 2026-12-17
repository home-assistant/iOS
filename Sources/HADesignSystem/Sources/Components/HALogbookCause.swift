#if !os(watchOS)
import HAIconic

/// What caused an entry of the logbook, as its badge draws it: a person by their initials,
/// anything else (an automation, a script, an integration, another entity) by an icon.
public enum HALogbookCause: Equatable, Sendable {
    case user(initials: String)
    case icon(MaterialDesignIcons)
}
#endif
