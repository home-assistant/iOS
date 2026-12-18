/// What a tap on the install button of an `update-actions` feature does, for the feature's
/// `backup` option.
public enum UpdateInstallStep: Equatable, Sendable {
    /// Installs, backing up first or not.
    case install(backup: Bool)
    /// Asks whether to back up first.
    case ask
}
