import Foundation

/// The entity whose details are being shown, as the item a sheet is presented for.
struct DashboardMoreInfoTarget: Identifiable, Equatable {
    let entityId: String

    var id: String { entityId }
}
