import Foundation
import Shared

/// Assist asked for over the app's own pages: from the dashboards' menu, the tab bar, a card, or a
/// link that opens the app on it.
struct NativeHomeAssistRequest: Identifiable, Equatable {
    let id = UUID()
    /// The pipeline to talk to. Empty is the server's preferred one.
    var pipelineId = ""
    /// Whether Assist starts listening as it opens.
    var startsListening = false
    /// The server to talk to, when a link names one. `nil` is the server whose pages are shown.
    var serverIdentifier: Identifier<Server>?

    /// The server Assist talks to: the one asked for, while it is still set up, or else `shown`.
    func server(shown: Server) -> Server {
        serverIdentifier.flatMap { identifier in
            Current.servers.all.first { $0.identifier == identifier }
        } ?? shown
    }
}
