import Foundation

/// Who is signed in, as `auth/current_user` answers: what the profile's user card says, whether
/// they can change a password here, and their multi-factor authentication modules.
public struct ProfileUser: Equatable, Sendable {
    public let id: String
    public let name: String
    public let isOwner: Bool
    public let isAdmin: Bool
    /// Whether they sign in with a username and password Home Assistant keeps, the only kind of
    /// login whose password the profile changes.
    public let hasHomeAssistantCredentials: Bool
    public let mfaModules: [ProfileMFAModule]

    public init(
        id: String,
        name: String,
        isOwner: Bool = false,
        isAdmin: Bool = false,
        hasHomeAssistantCredentials: Bool = false,
        mfaModules: [ProfileMFAModule] = []
    ) {
        self.id = id
        self.name = name
        self.isOwner = isOwner
        self.isAdmin = isAdmin
        self.hasHomeAssistantCredentials = hasHomeAssistantCredentials
        self.mfaModules = mfaModules
    }

    /// Reads the server's answer. `nil` without an id.
    public init?(value: HADashboardValue) {
        guard let id = value["id"]?.stringValue else {
            return nil
        }
        let providers = (value["credentials"]?.arrayValue ?? []).compactMap { $0["auth_provider_type"]?.stringValue }
        self.init(
            id: id,
            name: value["name"]?.stringValue ?? "",
            isOwner: value["is_owner"]?.boolValue ?? false,
            isAdmin: value["is_admin"]?.boolValue ?? false,
            hasHomeAssistantCredentials: providers.contains(Self.homeAssistantProvider),
            mfaModules: (value["mfa_modules"]?.arrayValue ?? []).compactMap(ProfileMFAModule.init(value:))
        )
    }

    /// The auth provider of the usernames and passwords Home Assistant keeps itself.
    public static let homeAssistantProvider = "homeassistant"
}
