import Foundation
import HAKit

public extension HAEntity {
    func applying(_ digest: WatchStateDigest) -> HAEntity? {
        guard digest.state != state,
              let updated = Date.decode(unknown: digest.lastUpdated),
              updated > lastUpdated else {
            return nil
        }
        var entity = self
        entity.state = digest.state
        entity.lastChanged = updated
        entity.lastUpdated = updated
        return entity
    }
}
