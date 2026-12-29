import Foundation

/// The fields of an entity's entry in the server's entity registry that the native interface
/// changes, each by its name on the wire.
///
/// These are the only fields ``UpdateEntityRegistryEntryAppIntent`` sends: a change with any other
/// is refused.
public enum EntityRegistryEntryField: String, CaseIterable, Sendable {
    case areaId = "area_id"
    case deviceClass = "device_class"
    case disabledBy = "disabled_by"
    case hiddenBy = "hidden_by"
    case icon
    case name
    case newEntityId = "new_entity_id"
    case options
    case optionsDomain = "options_domain"

    /// Whether these are changes to an entry: there is at least one, all of them are to fields of
    /// this list, and the options of a domain come as an object together with their domain.
    public static func allows(_ changes: [String: Any]) -> Bool {
        let fields = changes.keys.map(EntityRegistryEntryField.init(rawValue:))
        guard !fields.isEmpty, !fields.contains(nil) else {
            return false
        }
        guard fields.contains(.options) || fields.contains(.optionsDomain) else {
            return true
        }
        return changes[options.rawValue] is [String: Any] && changes[optionsDomain.rawValue] is String
    }
}
