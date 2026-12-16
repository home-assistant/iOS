import Foundation

/// The entity whose details are being shown, as the item a sheet is presented for.
struct DashboardMoreInfoTarget: Identifiable, Equatable {
    let entityId: String
    /// What was tapped to open the details, which the sheet grows out of.
    var sourceID: String?

    var id: String { entityId }
}
