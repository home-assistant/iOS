import Shared

/// What the frontend keeps on the server that the TV follows: another device may change it.
enum TVFrontendSetting: String, CaseIterable {
    /// The order of the user's sidebar, and what they hid from it.
    case sidebar
    /// The dashboard the user opens on.
    case core
    /// The one everybody opens on, unless they chose their own.
    case systemCore = "system_core"
    /// The theme of the user's profile.
    case theme
    /// How the user wants words, numbers and times.
    case language

    /// What the frontend saves it under.
    var key: String {
        self == .systemCore ? Self.core.rawValue : rawValue
    }

    var subscription: DashboardServerSubscription {
        self == .systemCore ? .frontendSystemData : .frontendUserData
    }

    /// Whether the tabs come from it. The others are among what the pages are drawn from.
    var isOfSidebar: Bool {
        switch self {
        case .sidebar, .core, .systemCore: true
        case .theme, .language: false
        }
    }

    /// Asks for it once, for a server from before it could be followed.
    ///
    /// - Returns: `nil` when the server did not answer, and `null` when nothing is saved.
    func read(serverId: String) async -> HADashboardValue? {
        let answer = self == .systemCore
            ? try? await GetFrontendSystemDataAppIntent(serverId: serverId, key: key).perform().value
            : try? await GetFrontendUserDataAppIntent(serverId: serverId, key: key).perform().value
        return HADashboardValue(jsonText: answer ?? nil).map { $0["value"] ?? .null }
    }
}
