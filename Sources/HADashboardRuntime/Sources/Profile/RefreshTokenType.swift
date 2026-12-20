import Foundation

/// What a refresh token is for, the frontend's `RefreshTokenType` (`src/data/refresh_token.ts`).
public enum RefreshTokenType: String, CaseIterable, Hashable, Sendable {
    /// A session someone signed in to.
    case normal
    /// A token made in the profile for a script, valid for years.
    case longLivedAccessToken = "long_lived_access_token"
    /// A kind this app does not know. It is listed with neither the sessions nor the access
    /// tokens, as the frontend does.
    case unknown

    /// Maps what the server sends to a case, and anything unmapped to `unknown`.
    public init(serverValue: String) {
        self = Self(rawValue: serverValue) ?? .unknown
    }
}
