import Shared

/// The members of `Current` tests replace, captured so they can be put back.
///
/// `.sharedState` takes one before every test and restores it after, so a test that swaps
/// `Current.servers` or freezes `Current.date` and forgets to undo it cannot leave the change to
/// every test after it. Leftover fake servers are the expensive case: each sensor signal then sends
/// an update to every one of them, and each failed update keeps retrying for the rest of the run.
///
/// Lazily created members (`webhooks`, `kiosk`, `hinge`, `activeState` and the like) are left out,
/// since reading them here would create them.
public struct CurrentSnapshot {
    private let restorers: [() -> Void]

    /// Captures the members of `environment`, which defaults to whatever `Current` resolves to here.
    public init(of environment: AppEnvironment = Current) {
        func keep(_ keyPath: ReferenceWritableKeyPath<AppEnvironment, some Any>) -> () -> Void {
            let value = environment[keyPath: keyPath]
            return { environment[keyPath: keyPath] = value }
        }

        self.restorers = [
            keep(\.servers),
            keep(\.cachedApis),
            keep(\.sensors),
            keep(\.settingsStore),
            keep(\.modelManager),
            keep(\.connectivity),
            keep(\.device),
            keep(\.location),
            keep(\.locationManager),
            keep(\.focusStatus),
            keep(\.focusFilter),
            keep(\.motion),
            keep(\.pedometer),
            keep(\.barometer),
            keep(\.barometerObserver),
            keep(\.healthKitService),
            keep(\.matter),
            keep(\.isAppExtension),
            keep(\.isTestFlight),
            keep(\.isCatalyst),
            keep(\.backgroundTask),
            keep(\.websiteDataStoreHandler),
            keep(\.appDatabaseUpdater),
            keep(\.panelsUpdater),
            keep(\.notificationDispatcher),
            keep(\.clientEventStore),
            keep(\.isPerformingSingleShotLocationQuery),
        ] + Self.closures(of: environment) + Self.sessionValues(of: environment)
    }

    /// The members that hold closures, read and written with their concrete types. Going through
    /// `keep`'s generic key path wraps a closure in a reabstraction thunk on the way out and another
    /// on the way back in, so every `.sharedState` test nested the previous closures one level
    /// deeper, until calling one (`Current.database()` on a background queue) overflowed the stack.
    private static func closures(of environment: AppEnvironment) -> [() -> Void] {
        let date = environment.date
        let calendar = environment.calendar
        let database = environment.database
        let bonjour = environment.bonjour
        let magicItemProvider = environment.magicItemProvider
        let appEntitiesModel = environment.appEntitiesModel
        let areasProvider = environment.areasProvider
        let frontendTheme = environment.frontendTheme
        let calendarsModel = environment.calendarsModel
        let customWidgets = environment.customWidgets
        let watchConfig = environment.watchConfig
        let carPlayConfig = environment.carPlayConfig
        let requestSensorPermissions = environment.requestSensorPermissions
        let screenBrightness = environment.screenBrightness
        let setScreenBrightness = environment.setScreenBrightness
        let application = environment.application
        return [
            { environment.date = date },
            { environment.calendar = calendar },
            { environment.database = database },
            { environment.bonjour = bonjour },
            { environment.magicItemProvider = magicItemProvider },
            { environment.appEntitiesModel = appEntitiesModel },
            { environment.areasProvider = areasProvider },
            { environment.frontendTheme = frontendTheme },
            { environment.calendarsModel = calendarsModel },
            { environment.customWidgets = customWidgets },
            { environment.watchConfig = watchConfig },
            { environment.carPlayConfig = carPlayConfig },
            { environment.requestSensorPermissions = requestSensorPermissions },
            { environment.screenBrightness = screenBrightness },
            { environment.setScreenBrightness = setScreenBrightness },
            { environment.application = application },
        ]
    }

    /// The session values object is shared by every environment, so putting the member back is not
    /// enough: a handled invitation link leaves its URL on it, and the onboarding screens shown by
    /// later tests would open on that invitation.
    private static func sessionValues(of environment: AppEnvironment) -> [() -> Void] {
        let inviteURL = environment.appSessionValues.inviteURL
        return [{ environment.appSessionValues.inviteURL = inviteURL }]
    }

    /// Puts every captured member back.
    public func restore() {
        for restore in restorers {
            restore()
        }
    }
}
