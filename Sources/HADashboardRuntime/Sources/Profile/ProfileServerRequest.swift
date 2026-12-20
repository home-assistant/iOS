import Foundation

/// What the profile reads from the server or changes on it, with the fields its command is sent
/// with, as the frontend sends them. Which command that is, is the host's to name.
public enum ProfileServerRequest: Equatable, Sendable {
    /// Who is signed in, with their multi-factor authentication modules.
    case currentUser
    /// What the frontend keeps for the user under a key.
    case userData(FrontendUserDataKey)
    /// Saves what the frontend keeps for the user under a key.
    case saveUserData(FrontendUserDataKey, HADashboardValue)
    /// The server's themes.
    case themes
    /// The sidebar's panels, which name the dashboards the server generates.
    case panels
    /// The user's own dashboards.
    case dashboards
    case refreshTokens
    case changePassword(current: String, new: String)
    case deleteRefreshToken(id: String)
    /// Deletes the user's refresh tokens, of a type or all of them, and the one this session runs
    /// on only when asked to.
    case deleteAllRefreshTokens(type: RefreshTokenType?, includingCurrent: Bool)
    case setRefreshTokenExpiry(id: String, isEnabled: Bool)
    /// Makes a long-lived access token. The server answers with the token itself.
    case createLongLivedAccessToken(name: String)
    /// Stops a multi-factor authentication module asking the user.
    case disableMFAModule(id: String)

    /// The fields the command is sent with, besides its type.
    public var data: HADashboardValue {
        switch self {
        case .currentUser, .themes, .panels, .dashboards, .refreshTokens:
            [:]
        case let .userData(key):
            ["key": .string(key.rawValue)]
        case let .saveUserData(key, value):
            ["key": .string(key.rawValue), "value": value]
        case let .changePassword(current, new):
            ["current_password": .string(current), "new_password": .string(new)]
        case let .deleteRefreshToken(id):
            ["refresh_token_id": .string(id)]
        case let .deleteAllRefreshTokens(type, includingCurrent):
            if let type {
                ["token_type": .string(type.rawValue), "delete_current_token": .bool(includingCurrent)]
            } else {
                ["delete_current_token": .bool(includingCurrent)]
            }
        case let .setRefreshTokenExpiry(id, isEnabled):
            ["refresh_token_id": .string(id), "enable_expiry": .bool(isEnabled)]
        case let .createLongLivedAccessToken(name):
            ["lifespan": .number(Double(Self.longLivedAccessTokenLifespan)), "client_name": .string(name)]
        case let .disableMFAModule(id):
            ["mfa_module_id": .string(id)]
        }
    }

    /// Whether it changes what the pages are drawn from (the user's language, formats or theme),
    /// which the host reads again once it is saved.
    public var changesHowPagesAreDrawn: Bool {
        if case let .saveUserData(key, _) = self {
            return key == .language || key == .theme
        }
        return false
    }

    /// How many days a long-lived access token made in the profile lasts: ten years.
    public static let longLivedAccessTokenLifespan = 3650
}
