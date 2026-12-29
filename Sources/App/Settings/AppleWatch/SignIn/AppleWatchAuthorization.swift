import Foundation
import Shared

/// A login the watch has yet to use. It is kept so that a watch that did not answer can be sent it again,
/// without the person logging in again.
struct AppleWatchAuthorization: Equatable {
    /// Home Assistant takes the code for ten minutes. The last one is left to the watch.
    private static let lifetime: TimeInterval = 9 * 60

    let code: String
    private let expiration: Date

    init(code: String) {
        self.code = code
        self.expiration = Current.date().addingTimeInterval(Self.lifetime)
    }

    var isExpired: Bool {
        Current.date() >= expiration
    }
}
