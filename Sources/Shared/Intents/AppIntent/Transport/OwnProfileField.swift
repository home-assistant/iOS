import Foundation

/// What users change of their own profile (`person/update_own_profile`), each by its name on the
/// wire: their name, and their picture's address or none.
///
/// These are the only fields the profile sends: a change with any other is refused.
public enum OwnProfileField: String, CaseIterable, Sendable {
    case name
    case picture

    /// Whether these are changes to one's own profile: there is at least one, the name is not
    /// empty, and the picture is an address or none.
    public static func allows(_ changes: [String: Any]) -> Bool {
        !changes.isEmpty && changes.allSatisfy { key, value in
            switch OwnProfileField(rawValue: key) {
            case .name:
                (value as? String)?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
            case .picture:
                value is NSNull || (value as? String)?.isEmpty == false
            case nil:
                false
            }
        }
    }
}
