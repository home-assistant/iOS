import Foundation

/// What an app's page asks the Supervisor to do to the app with a button, which shows that it
/// runs.
enum AppAction: String, CaseIterable {
    case install
    case start
    case stop
    case restart
    case rebuild
    case uninstall
}
