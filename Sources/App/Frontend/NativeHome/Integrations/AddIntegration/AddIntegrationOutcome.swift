import Foundation

/// What picking something in "Add integration" leads to.
enum AddIntegrationOutcome: Equatable {
    case open(AddIntegrationDestination)
    /// The frontend says or asks something first.
    case ask(AddIntegrationQuestion)
    /// The server could not be asked, with what it said.
    case failed(String?)
}
