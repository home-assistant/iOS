import Foundation
import HADashboardUIKit

/// What ``DashboardPanelsPreviewHost`` answers the profile with: an owner signed in with a
/// password and an authenticator app to set up, two themes, the server's own dashboards and one of
/// the user's, three sessions and two long-lived access tokens. What the profile saves or deletes
/// is kept here, so the demo shows it.
@MainActor
public final class DashboardProfilePreviewServer {
    /// The user's data by key, as the frontend saved it.
    public var userData: [FrontendUserDataKey: HADashboardValue]
    public var mfaModules: [HADashboardValue] = [
        ["id": "totp", "name": "Authenticator app", "enabled": false],
        ["id": "notify", "name": "Notify", "enabled": true],
    ]
    public var tokens: [HADashboardValue]
    /// What the user is called.
    public var userName = "Alex Johnson"
    /// What the server says to every change while it is set, which then changes nothing: to draw
    /// a failure.
    public var refusal: DashboardPanelError?

    public init(language: HADashboardValue? = nil, now: Date = Date()) {
        self.userData = [
            .language: language ?? .null,
            .theme: ["theme": "default", "dark": false],
            .core: ["default_panel": "home"],
        ]
        func date(_ interval: TimeInterval) -> HADashboardValue {
            let formatter = ISO8601DateFormatter()
            return .string(formatter.string(from: now.addingTimeInterval(interval)))
        }
        // Whole days and hours under a day, which read the same whatever the date: weeks and months
        // are counted on the calendar.
        let hour: TimeInterval = 3600
        let day = 24 * hour
        self.tokens = [
            [
                "id": "web", "client_id": "https://demo.home-assistant.io/", "client_name": .null,
                "type": "normal", "created_at": date(-4 * day), "expire_at": date(4 * day),
                "last_used_at": date(-3 * hour), "last_used_ip": "192.0.2.24", "is_current": false,
            ],
            [
                "id": "phone", "client_id": "https://home-assistant.io/iOS", "client_name": .null,
                "type": "normal", "created_at": date(-2 * day), "expire_at": .null,
                "last_used_at": date(-60), "last_used_ip": "192.0.2.10", "is_current": true,
            ],
            [
                "id": "tablet", "client_id": "https://home-assistant.io/android", "client_name": .null,
                "type": "normal", "created_at": date(-1 * day), "expire_at": date(3 * day),
                "last_used_at": .null, "last_used_ip": .null, "is_current": false,
            ],
            [
                "id": "node-red", "client_id": .null, "client_name": "Node-RED",
                "type": "long_lived_access_token", "created_at": date(-4 * day), "expire_at": date(3646 * day),
                "is_current": false,
            ],
            [
                "id": "backup", "client_id": .null, "client_name": "Backup script",
                "type": "long_lived_access_token", "created_at": date(-20 * hour), "expire_at": date(3650 * day),
                "is_current": false,
            ],
        ]
    }

    /// The answer to a request, as a server would give it.
    public func answer(_ request: ProfileServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        if let refusal, Self.isChange(request) {
            return .failure(refusal)
        }
        switch request {
        case .currentUser:
            return .success([
                "id": "preview-user",
                "name": .string(userName),
                "is_owner": true,
                "is_admin": true,
                "credentials": [["auth_provider_type": "homeassistant", "auth_provider_id": .null]],
                "mfa_modules": .array(mfaModules),
            ])
        case let .userData(key):
            return .success(["value": userData[key] ?? .null])
        case let .saveUserData(key, value):
            userData[key] = value
            return .success(.null)
        case .themes:
            return .success([
                "themes": [
                    "Midnight": ["primary-color": "#5c6bc0", "modes": ["light": [:], "dark": [:]]],
                    "ocean": ["primary-color": "#00838f"],
                ],
                "default_theme": "default",
                "default_dark_theme": .null,
            ])
        case .panels:
            return .success([
                "home": ["url_path": "home", "icon": "mdi:home", "title": "home", "component_name": "home"],
                "energy": ["url_path": "energy", "icon": "mdi:lightning-bolt", "title": "energy"],
                "map": ["url_path": "map", "icon": "mdi:tooltip-account", "title": "map"],
            ])
        case .dashboards:
            return .success([
                ["url_path": "dashboard-rooms", "title": "Rooms", "icon": "mdi:sofa", "require_admin": false],
            ])
        case .refreshTokens:
            return .success(.array(tokens))
        case let .changePassword(current, _):
            return current == Self.wrongPassword
                ? .failure(DashboardPanelError(message: "Invalid current password"))
                : .success(.null)
        case let .deleteRefreshToken(id):
            tokens.removeAll { $0["id"]?.stringValue == id }
            return .success(.null)
        case let .deleteAllRefreshTokens(type, includingCurrent):
            tokens.removeAll { token in
                (type == nil || token["type"]?.stringValue == type?.rawValue)
                    && (includingCurrent || token["is_current"]?.boolValue != true)
            }
            return .success(.null)
        case let .setRefreshTokenExpiry(id, isEnabled):
            tokens = tokens.map { token in
                guard token["id"]?.stringValue == id, var fields = token.objectValue else {
                    return token
                }
                fields["expire_at"] = isEnabled
                    ? .string(ISO8601DateFormatter().string(from: Date().addingTimeInterval(90 * 24 * 3600)))
                    : .null
                return .object(fields)
            }
            return .success(.null)
        case let .createLongLivedAccessToken(name):
            tokens.append([
                "id": .string(UUID().uuidString), "client_id": .null, "client_name": .string(name),
                "type": "long_lived_access_token",
                "created_at": .string(ISO8601DateFormatter().string(from: Date())), "is_current": false,
            ])
            return .success("eyJhbGciOiJIUzI1NiJ9.preview-token")
        case let .disableMFAModule(id):
            mfaModules = mfaModules.map { module in
                guard module["id"]?.stringValue == id, var fields = module.objectValue else {
                    return module
                }
                fields["enabled"] = false
                return .object(fields)
            }
            return .success(.null)
        case let .updateOwnProfile(name, _):
            userName = name ?? userName
            return .success(.null)
        }
    }

    private static func isChange(_ request: ProfileServerRequest) -> Bool {
        switch request {
        case .currentUser, .userData, .themes, .panels, .dashboards, .refreshTokens: false
        case .saveUserData, .changePassword, .deleteRefreshToken, .deleteAllRefreshTokens, .setRefreshTokenExpiry,
             .createLongLivedAccessToken, .disableMFAModule, .updateOwnProfile: true
        }
    }

    /// The current password the preview server turns down, to show the failure.
    public static let wrongPassword = "wrong"
}
