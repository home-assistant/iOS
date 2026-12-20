import Foundation

/// One of the multi-factor authentication modules the server offers the user (`mfa_modules` of
/// `auth/current_user`), and whether the user set it up.
public struct ProfileMFAModule: Equatable, Hashable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let isEnabled: Bool

    public init(id: String, name: String, isEnabled: Bool) {
        self.id = id
        self.name = name
        self.isEnabled = isEnabled
    }

    /// Reads one module of the server's answer. `nil` without an id.
    public init?(value: HADashboardValue) {
        guard let id = value["id"]?.stringValue else {
            return nil
        }
        self.init(id: id, name: value["name"]?.stringValue ?? id, isEnabled: value["enabled"]?.boolValue ?? false)
    }
}
