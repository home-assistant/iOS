import Foundation
import HADashboardKit

/// The signed-in user, as far as a dashboard cares.
public struct DashboardUser: Equatable, Sendable {
    public let id: String
    public let name: String?
    /// Administrators get the cards and shortcuts that lead into the settings.
    public let isAdmin: Bool

    public init(id: String, name: String? = nil, isAdmin: Bool = false) {
        self.id = id
        self.name = name
        self.isAdmin = isAdmin
    }
}
