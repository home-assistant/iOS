import Foundation
import Shared

/// Persists the previous app's handoff phase in the app-group defaults, so a relaunch lands on the
/// transfer screen instead of reconnecting. Readable without the main actor, for launch-time checks.
enum AppMigrationHandoffStore {
    private static let phaseKey = AppMigrationHandoff.phaseDefaultsKey
    private static let sessionIDKey = AppMigrationHandoff.sessionIDDefaultsKey
    private static let sessionKeyKey = "appMigrationHandoffSessionKey"
    private static let startedHereKey = "appMigrationHandoffStartedHere"

    /// The keys above: they describe this app's own handoff and must never travel to the new app.
    static let defaultsKeys: Set<String> = [phaseKey, sessionIDKey, sessionKeyKey, startedHereKey]

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: AppConstants.AppGroupID)
    }

    static var isActive: Bool {
        AppMigrationHandoff.isActive
    }

    /// A phase saved by a build that did not record the session falls back to one nothing can match.
    private static var storedSessionID: UUID {
        defaults?.string(forKey: sessionIDKey).flatMap(UUID.init(uuidString:)) ?? UUID()
    }

    static func load() -> AppMigrationHandoffPhase? {
        switch AppMigrationHandoff.phase {
        case "requested":
            guard let id = defaults?.string(forKey: sessionIDKey).flatMap(UUID.init(uuidString:)),
                  let key = defaults?.string(forKey: sessionKeyKey),
                  let session = AppMigrationSession(id: id, keyString: key) else { return nil }
            return .requested(session, startedHere: defaults?.bool(forKey: startedHereKey) ?? false)
        case AppMigrationHandoff.handedOffPhase:
            return .handedOff(sessionID: storedSessionID)
        case "erased":
            save(nil)
            return nil
        default:
            return nil
        }
    }

    static func save(_ phase: AppMigrationHandoffPhase?) {
        guard let defaults else { return }
        defaults.removeObject(forKey: sessionIDKey)
        defaults.removeObject(forKey: sessionKeyKey)
        defaults.removeObject(forKey: startedHereKey)
        switch phase {
        case let .requested(session, startedHere):
            AppMigrationHandoff.recordHandedOff(sessionID: nil)
            defaults.set("requested", forKey: phaseKey)
            defaults.set(session.id.uuidString, forKey: sessionIDKey)
            defaults.set(session.keyString, forKey: sessionKeyKey)
            defaults.set(startedHere, forKey: startedHereKey)
        case let .handedOff(sessionID):
            defaults.set(AppMigrationHandoff.handedOffPhase, forKey: phaseKey)
            defaults.set(sessionID.uuidString, forKey: sessionIDKey)
            AppMigrationHandoff.recordHandedOff(sessionID: sessionID)
        case nil:
            AppMigrationHandoff.recordHandedOff(sessionID: nil)
            defaults.removeObject(forKey: phaseKey)
        }
    }
}
