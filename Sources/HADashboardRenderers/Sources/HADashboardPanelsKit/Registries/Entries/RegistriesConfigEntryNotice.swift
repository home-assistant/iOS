import Foundation

/// What the menu of an integration's entry says once the server did what was asked.
enum RegistriesConfigEntryNotice: String, Equatable {
    case reloaded
    case reloadNeedsRestart
    case disableNeedsRestart
    case enableNeedsRestart
    case deleteNeedsRestart
}
