import Foundation

/// Something a tap asked for that the native dashboard cannot do, to be said in an alert rather
/// than swapped for something else.
struct NativeHomeUnsupportedAction: Identifiable, Equatable {
    let id = UUID()
    let message: String
    /// What the alert is headed with when it is not that something has no native version: a link
    /// that leads nowhere on this server.
    var title: String?
}
