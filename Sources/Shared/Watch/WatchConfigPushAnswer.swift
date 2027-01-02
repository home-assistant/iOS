import Foundation

/// What the iPhone's answer to a configuration the watch sent means for the watch's own copy, which may have
/// been edited again in the meantime.
public enum WatchConfigPushAnswer: Equatable {
    /// The watch still has what it sent: the iPhone's answer takes its place.
    case adopt
    /// The watch was edited since. Its copy stays, and the answer only tells which one the iPhone has.
    case superseded
    /// A later answer was adopted already, so there is nothing left to do.
    case outdated

    /// - Parameters:
    ///   - sent: when the configuration that was sent was last modified.
    ///   - local: when the one the watch has now was.
    ///   - synced: when the last one the watch and the iPhone agreed on was.
    public init(sent: Double?, local: Double?, synced: Double?) {
        if sent == local {
            self = .adopt
        } else if local == synced {
            self = .outdated
        } else {
            self = .superseded
        }
    }
}
