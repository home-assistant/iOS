import HAKit

/// A lock's `lock-open-door` feature: one button that opens the door, after a second tap. The
/// frontend's `hui-lock-open-door-card-feature`, with the rules of `data/lock.ts` it uses.
public enum LockOpenDoorFeature {
    /// Whether the entity can show the feature: a lock that can open the door.
    public static func supports(_ entity: HAEntity) -> Bool {
        entity.domain == Domain.lock.rawValue
            && LockFeature.open.isSupported(by: DashboardEntityAttributes(entity).supportedFeatures)
    }

    /// `canOpen`: a lock that only assumes its state can always be asked; any other not while it
    /// is open or on its way somewhere.
    public static func canOpen(_ entity: HAEntity) -> Bool {
        guard entity.state != Domain.State.unavailable.rawValue else {
            return false
        }
        let isAssumed = DashboardEntityAttributes(entity).bool("assumed_state") == true
        let waiting: [Domain.State] = [.opening, .unlocking, .locking]
        return isAssumed
            || (entity.state != Domain.State.open.rawValue && !waiting.map(\.rawValue).contains(entity.state))
    }

    /// Whether the lock asks for a code, which is typed in its details.
    public static func needsCode(_ entity: HAEntity) -> Bool {
        DashboardEntityAttributes(entity).string("code_format")?.isEmpty == false
    }
}
