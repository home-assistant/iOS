import Foundation

/// Whether this app has handed its setup to the other app, read from the app group so the
/// extensions and the watch relay stop talking to the servers as well, not only the main process.
/// iOS keeps the servers' keychain items when the app is deleted but not its defaults, so a completed
/// handoff is recorded in the keychain too and a reinstalled app does not reconnect.
public enum AppMigrationHandoff {
    public static let phaseDefaultsKey = "appMigrationHandoffPhase"
    public static let sessionIDDefaultsKey = "appMigrationHandoffSessionID"
    public static let handedOffPhase = "handedOff"

    private static let keychainKey = "handed-off-session"

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: AppConstants.AppGroupID)
    }

    private static var keychain: AppConstants.AppKeychain {
        AppConstants.AppKeychain(service: "\(AppConstants.BundleID).app-migration-handoff")
    }

    private static let restoredOnce: Void = restoreAfterReinstall()

    public static var phase: String? {
        _ = restoredOnce
        return defaults?.string(forKey: phaseDefaultsKey)
    }

    public static var isActive: Bool {
        phase != nil
    }

    public static func recordHandedOff(sessionID: UUID?) {
        do {
            if let sessionID {
                try keychain.set(Data(sessionID.uuidString.utf8), key: keychainKey)
            } else {
                try keychain.remove(keychainKey)
            }
        } catch {
            Current.Log.error("Failed to update the handoff record in the keychain: \(error)")
        }
    }

    static func restoreAfterReinstall() {
        guard let defaults, defaults.string(forKey: phaseDefaultsKey) == nil,
              let sessionID = keychain[keychainKey] else { return }
        defaults.set(sessionID, forKey: sessionIDDefaultsKey)
        defaults.set(handedOffPhase, forKey: phaseDefaultsKey)
    }
}
