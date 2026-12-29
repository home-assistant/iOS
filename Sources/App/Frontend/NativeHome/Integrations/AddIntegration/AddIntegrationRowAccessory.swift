import Foundation

/// What a row of "Add integration" ends with.
enum AddIntegrationRowAccessory: Equatable {
    /// It leads to a page.
    case page
    /// It leads to a page with this many devices.
    case count(Int)
    /// It starts a set-up.
    case add
}
