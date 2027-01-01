import Foundation

/// What an app's page tells in an alert: that something it was asked to do failed, or what one of
/// its chips means.
struct AppNotice: Identifiable {
    let id = UUID()
    let title: String
    var text: String?
    /// Whether the alert offers the Supervisor's logs, where its errors are explained.
    var offersLogs = false
}
