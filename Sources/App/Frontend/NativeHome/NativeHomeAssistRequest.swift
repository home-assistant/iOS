import Foundation

/// Assist asked for over the app's own pages: from the dashboards' menu, the tab bar, a card, or a
/// link that opens the app on it.
struct NativeHomeAssistRequest: Identifiable, Equatable {
    let id = UUID()
    /// The pipeline to talk to. Empty is the server's preferred one.
    var pipelineId = ""
    /// Whether Assist starts listening as it opens.
    var startsListening = false
}
