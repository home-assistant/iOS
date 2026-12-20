import Foundation

/// Which app a session's token was issued to, by the client id it signed in with: the frontend
/// names the companion apps, and shows any other client by its own name.
public enum RefreshTokenClient: String, CaseIterable, Hashable, Sendable {
    case iOS = "https://home-assistant.io/iOS"
    case android = "https://home-assistant.io/android"
    /// Any other client: a browser, or a program that signs in on its own.
    case unknown

    /// Maps a client id to a case, and any other to `unknown`.
    public init(clientId: String) {
        self = Self(rawValue: clientId) ?? .unknown
    }
}
