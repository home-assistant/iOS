import Foundation

/// The Apple TV app's dependencies.
///
/// It has the names the iPhone app's own `AppEnvironment` has for the same things, and nothing it
/// does not need, so that the files the two apps share (the App Intents, the dashboards' words)
/// compile here as they are written.
public final class AppEnvironment {
    public var Log = Logger()
    public var localized = LocalizedManager()
    public var servers = ServerManager()
}

/// The one ``AppEnvironment``. Read from it only: it is assigned to in tests.
public let Current = AppEnvironment()
