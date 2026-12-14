import Foundation
import Shared

/// An alert as the Alerts screen lists it, with the servers whose Core version it covers.
struct ServerAlertListItem: Identifiable, Equatable {
    let alert: ServerAlert
    /// Names of the user's servers the alert's Core versions cover, shown as badges on its row.
    let affectedServerNames: [String]

    var id: String { alert.id }
}
