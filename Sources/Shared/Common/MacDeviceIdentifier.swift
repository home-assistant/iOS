#if os(macOS)
import Foundation

/// What stands in for `UIDevice.identifierForVendor`, which AppKit has no counterpart of: an identifier
/// made up once and kept in the app group, so the app's extensions have the same.
enum MacDeviceIdentifier {
    private static let key = "macDeviceIdentifier"

    static let current: String = {
        let defaults = UserDefaults(suiteName: AppConstants.AppGroupID) ?? .standard
        if let stored = defaults.string(forKey: key) {
            return stored
        }
        let created = UUID().uuidString
        defaults.set(created, forKey: key)
        return created
    }()
}
#endif
