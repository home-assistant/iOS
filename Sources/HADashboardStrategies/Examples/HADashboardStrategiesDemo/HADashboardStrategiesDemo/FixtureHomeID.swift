import HADashboardStrategies

/// The homes the demo can generate dashboards for. Each is a file of server replies in the app's
/// bundle, except the empty server, which has nothing to read.
enum FixtureHomeID: String, CaseIterable, Identifiable {
    case familyHouse = "family-house"
    case studioFlat = "studio-flat"
    case emptyServer = "empty-server"

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .familyHouse: return "Family house"
        case .studioFlat: return "Studio flat"
        case .emptyServer: return "Empty server"
        }
    }

    var summary: String {
        switch self {
        case .familyHouse:
            return "Two floors, a garage on none, a printer in no area, usage predictions and energy."
        case .studioFlat:
            return "Two areas without floors, a speaker in no area, no logbook or energy."
        case .emptyServer:
            return "Nothing set up yet: the dashboard's empty state."
        }
    }

    /// The home as a strategy reads it.
    ///
    /// - Parameter isAdmin: Whether the signed-in user is an administrator, who gets the cards and
    ///   buttons that lead into the settings.
    func snapshot(isAdmin: Bool) -> HomeAssistantSnapshot {
        let user = DashboardUser(id: "demo", name: "Alex", isAdmin: isAdmin)
        switch self {
        case .familyHouse, .studioFlat:
            return FixtureHomeLoader.snapshot(fromResource: rawValue, user: user)
        case .emptyServer:
            return HomeAssistantSnapshot(
                states: [DashboardEntityState(entityId: "zone.home", state: "0")],
                entities: [DashboardEntityRegistryEntry(entityId: "zone.home", platform: "zone")],
                panels: ["home"],
                user: user
            )
        }
    }
}
