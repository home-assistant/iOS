import Foundation

/// What the menu of an integration's entry asks or says in an alert, as the frontend's prompt,
/// confirmation and alert dialogs do.
enum RegistriesConfigEntryAlert: Equatable, Identifiable {
    /// Asks for the entry's new name.
    case rename(ConfigEntry)
    /// Asks for a sub-entry's new name.
    case renameSubentry(ConfigEntry, RegistriesSubentry)
    case confirmDisable(ConfigEntry)
    /// Asks before deleting the entry; the credentials it was set up with are asked about after.
    case confirmDelete(ConfigEntry, credentialsId: String?)
    case confirmDeleteSubentry(ConfigEntry, RegistriesSubentry)
    /// Asks whether the credentials a deleted entry was set up with go too.
    case confirmDeleteCredentials(id: String)
    case notice(RegistriesConfigEntryNotice)
    /// What the server said went wrong, empty when it gave no words.
    case failure(RegistriesConfigEntryFailure, message: String)

    var id: String {
        switch self {
        case let .rename(entry): "rename-\(entry.entryId)"
        case let .renameSubentry(entry, subentry): "rename-\(entry.entryId)-\(subentry.subentryId)"
        case let .confirmDisable(entry): "disable-\(entry.entryId)"
        case let .confirmDelete(entry, _): "delete-\(entry.entryId)"
        case let .confirmDeleteSubentry(entry, subentry): "delete-\(entry.entryId)-\(subentry.subentryId)"
        case let .confirmDeleteCredentials(id): "credentials-\(id)"
        case let .notice(notice): "notice-\(notice.rawValue)"
        case let .failure(failure, message): "failure-\(failure.rawValue)-\(message)"
        }
    }

    /// Whether the alert has a field to type a name in.
    var asksForName: Bool {
        switch self {
        case .rename, .renameSubentry: true
        default: false
        }
    }
}
