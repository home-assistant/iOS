#if os(tvOS)
import SwiftUI

/// The energy collections of the page being drawn, by `collection_key`, each made the first time a card asks
/// for it.
@MainActor
final class TVEnergyCollections: ObservableObject {
    private var collections: [String: TVEnergyCollection] = [:]

    func collection(for key: String?, timeZone: TimeZone) -> TVEnergyCollection {
        let key = key ?? EnergyCard.defaultCollectionKey
        if let collection = collections[key] {
            return collection
        }
        let collection = TVEnergyCollection(timeZone: timeZone)
        collections[key] = collection
        return collection
    }
}

extension EnvironmentValues {
    /// `nil` for a card that is on no page, in a preview.
    @Entry var tvEnergyCollections: TVEnergyCollections?
}
#endif
