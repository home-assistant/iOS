#if os(macOS)
import Foundation

/// What stands in for `UIDevice.identifierForVendor`, which AppKit has no counterpart of: an identifier
/// kept in the app group, so the app's extensions have the same. Someone coming from the Catalyst app keeps the
/// one that app had, and with it the registrations it owns; otherwise it is made up once.
enum MacDeviceIdentifier {
    private static let key = "macDeviceIdentifier"

    static let current: String = {
        let defaults = UserDefaults(suiteName: AppConstants.AppGroupID) ?? .standard
        if let stored = defaults.string(forKey: key) {
            return stored
        }
        let created = defaults.string(forKey: SettingsStore.integrationDeviceIDOwnerKey)
            ?? defaults.string(forKey: SettingsStore.integrationDeviceIDKey)
            ?? UUID().uuidString
        defaults.set(created, forKey: key)
        return created
    }()
}
#endif
