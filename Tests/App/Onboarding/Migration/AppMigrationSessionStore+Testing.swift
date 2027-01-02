@testable import HomeAssistant
import Shared

extension AppMigrationSessionStore {
    /// Tests start from a clean keychain; the app itself never forgets the session it applied.
    static func clearCompleted() {
        try? AppConstants.Keychain.remove(completedKey)
    }
}
