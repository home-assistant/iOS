import Foundation

/// What the app's own pages say about the server: whether what they draw is the server's as it
/// is now, on its way, or what was last heard from a server that cannot be reached.
enum NativeHomeConnectionStatus: Equatable {
    /// The server answers, and what is drawn is what it says.
    case connected
    /// The server is being reached: a spinner stands in the bar and what is drawn has no colour.
    case connecting
    /// The server has not been reached for a while: a banner says so over the pages.
    case disconnected
}
