import HADashboardUIKit
import SwiftUI

/// The energy collections of the dashboard being drawn, by `collection_key`, each made the first
/// time a card asks for it.
@MainActor
final class DashboardEnergyCollections: ObservableObject {
    private var collections: [String: DashboardEnergyCollection] = [:]

    func collection(for key: String?, timeZone: TimeZone) -> DashboardEnergyCollection {
        let key = key ?? EnergyCard.defaultCollectionKey
        if let collection = collections[key] {
            return collection
        }
        let collection = DashboardEnergyCollection(timeZone: timeZone)
        collections[key] = collection
        return collection
    }
}
