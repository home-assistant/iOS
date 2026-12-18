import HAKit

/// An update's `update-actions` feature: a button that skips the update and one that installs it,
/// backing up first as the feature's `backup` says. The frontend's
/// `hui-update-actions-card-feature`.
public enum UpdateActionsFeature {
    /// Whether the entity can show the feature: an update that can be installed from here.
    public static func supports(_ entity: HAEntity) -> Bool {
        entity.domain == Domain.update.rawValue && UpdateRules.supports(.install, entity)
    }

    private static func isActive(_ entity: HAEntity) -> Bool {
        EntityStateActivity.isActive(entityId: entity.entityId, state: entity.state)
    }

    /// Nothing to install unless an update is waiting or was skipped, and nothing while one is
    /// going in.
    public static func isInstallDisabled(_ entity: HAEntity) -> Bool {
        if entity.state == Domain.State.unavailable.rawValue {
            return true
        }
        return (!isActive(entity) && !UpdateRules.latestVersionIsSkipped(entity)) || UpdateRules.isInstalling(entity)
    }

    /// Nothing to skip unless an update is waiting and not skipped already, and nothing while one
    /// is going in.
    public static func isSkipDisabled(_ entity: HAEntity) -> Bool {
        if entity.state == Domain.State.unavailable.rawValue {
            return true
        }
        return UpdateRules.latestVersionIsSkipped(entity) || !isActive(entity) || UpdateRules.isInstalling(entity)
    }

    /// What install does: back up first only for an update that can and a feature that says
    /// `yes`, or ask when it says `ask`. With no `backup`, it does not back up.
    public static func install(_ entity: HAEntity, backup: HADashboardUpdateBackup?) -> UpdateInstallStep {
        let supportsBackup = UpdateRules.supports(.backup, entity)
        if supportsBackup, backup == .ask {
            return .ask
        }
        return .install(backup: supportsBackup && backup == .yes)
    }

    /// What the install action is sent with, besides the entity.
    public static func installData(backup: Bool) -> [String: HADashboardValue] {
        ["backup": .bool(backup)]
    }
}
