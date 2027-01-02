import SwiftUI

/// Opens a page of the server's settings from an entity's details: pushed onto the details when
/// the host draws the page and the details have a stack to push on, and asked of the host as a
/// navigation otherwise (which says so when the page has no native version).
@MainActor
struct DashboardMoreInfoPageLink {
    let entityId: String
    let context: DashboardContext
    let destination: DashboardConfigDestination
    let push: ((DashboardMoreInfoDestination) -> Void)?

    /// Where a tap on the page's address leads: `nil` for the host's navigation.
    func pushed(for path: String) -> DashboardMoreInfoDestination? {
        guard push != nil, destination(path) != nil else {
            return nil
        }
        return DashboardMoreInfoDestination(entityId: entityId, route: nil, address: path)
    }

    func open(_ path: String) {
        if let pushed = pushed(for: path) {
            push?(pushed)
        } else {
            context.perform(.navigate(path: path))
        }
    }
}
