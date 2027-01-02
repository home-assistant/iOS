import CryptoKit
import Foundation

/// An access token the watch-widget extension asked for itself, after the one of the watch app expired. Kept
/// only to spare the server a request for each refresh of a complication.
struct WatchWidgetAccessToken: Codable, Equatable {
    /// The session it belongs to, so that it is of no use once the watch is signed in anew.
    let sessionID: String
    var accessToken = ""
    var expiration = Date.distantPast
    /// The server refused a token that lasts until then, and with it any that doesn't last longer.
    var rejectedExpiration = Date.distantPast

    static func sessionID(refreshToken: String) -> String {
        Data(SHA256.hash(data: Data(refreshToken.utf8))).base64EncodedString()
    }
}
