import Foundation

/// What of the menu of an integration's entry the server refused, which titles what it said.
enum RegistriesConfigEntryFailure: String, Equatable {
    /// Enabling or disabling the entry.
    case enabling
    /// Deleting the credentials the entry was set up with.
    case deletingCredentials
    /// Anything else, which the frontend gives no title.
    case other
}
