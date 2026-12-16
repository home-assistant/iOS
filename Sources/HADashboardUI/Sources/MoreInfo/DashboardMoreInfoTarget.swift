import Foundation

/// The entity whose details are being shown, as the item a sheet is presented for.
public struct DashboardMoreInfoTarget: Identifiable, Equatable {
    public let entityId: String
    /// What was tapped to open the details, which the sheet grows out of.
    public var sourceID: String?

    public var id: String { entityId }

    public init(entityId: String, sourceID: String? = nil) {
        self.entityId = entityId
        self.sourceID = sourceID
    }
}
