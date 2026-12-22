import AppIntents
import Foundation
import Shared

/// An App Intent the app's own dashboards run to read from a server or act on it.
///
/// Every request a native dashboard makes goes through one of these, so that each is one unit
/// with a name, its parameters and nothing around it, which a widget, the watch or a test can run
/// the same way. They are hidden from Shortcuts (`isDiscoverable` is false on each): they serve
/// the app, hand back the server's reply as it came, and make no promise to people's shortcuts.
protocol DashboardServerAppIntent: AppIntent {
    /// The identifier of the server the intent is for.
    var serverId: String { get }
}

extension DashboardServerAppIntent {
    /// The server the intent is for.
    func server() throws -> Server {
        guard let server = Current.servers.all.first(where: { $0.identifier.rawValue == serverId }) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.noServer)
        }
        return server
    }
}
