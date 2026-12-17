import Foundation
import HAKit

/// What the tests build their homes from.
enum Fixtures {
    /// An entity in a state, as the server would report it.
    static func entity(_ entityId: String, _ state: String, _ attributes: [String: Any] = [:]) -> HAEntity? {
        try? HAEntity(
            entityId: entityId,
            state: state,
            lastChanged: Date(timeIntervalSince1970: 1_780_000_000),
            lastUpdated: Date(timeIntervalSince1970: 1_780_000_000),
            attributes: attributes,
            context: .init(id: entityId, userId: nil, parentId: nil)
        )
    }
}
