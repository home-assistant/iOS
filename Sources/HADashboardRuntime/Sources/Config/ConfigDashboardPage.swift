import Foundation
import HAIconic

/// A page of Home Assistant's settings, as its first screen lists them: the frontend's
/// `configSections.dashboard`, `dashboard_2` and `dashboard_3` (`panels/config/config-sections.ts`),
/// with the row for Home Assistant Cloud that `ha-config-dashboard` puts before them.
///
/// The frontend's own row for the app it runs in (`dashboard_external_settings`) is not here:
/// whoever draws the settings puts its own section in that place.
public enum ConfigDashboardPage: String, CaseIterable, Sendable {
    case cloud
    case devices
    case automations
    case areas
    case apps
    case marketplace
    case dashboards
    case connectivity
    case voiceAssistants = "voice_assistants"
    case people
    case system
    case tools
    case about

    /// The page's address on the server.
    public var path: String {
        switch self {
        case .cloud: "/config/cloud"
        case .devices: "/config/integrations"
        case .automations: "/config/automation"
        case .areas: "/config/areas"
        case .apps: "/config/apps"
        case .marketplace: "/marketplace"
        case .dashboards: "/config/lovelace/dashboards"
        case .connectivity: "/config/connectivity"
        case .voiceAssistants: "/config/voice-assistants"
        case .people: "/config/person"
        case .system: "/config/system"
        case .tools: "/config/tools"
        case .about: "/config/info"
        }
    }

    public var icon: MaterialDesignIcons {
        switch self {
        case .cloud: .linkVariantIcon
        case .devices: .devicesIcon
        case .automations: .robotIcon
        case .areas: .sofaIcon
        case .apps: .puzzleIcon
        case .marketplace: .storeIcon
        case .dashboards: .viewDashboardIcon
        case .connectivity: .accessPointNetworkIcon
        case .voiceAssistants: .microphoneIcon
        case .people: .accountIcon
        case .system: .cogIcon
        case .tools: .hammerIcon
        case .about: .informationOutlineIcon
        }
    }

    /// The colour of the disc the page's icon sits on, as the frontend writes it.
    public var iconColorHex: String {
        switch self {
        case .cloud: "#3B808E"
        case .devices: "#0D47A1"
        case .automations: "#518C43"
        case .areas: "#E48629"
        case .apps: "#F1C447"
        case .marketplace: "#7C4DFF"
        case .dashboards: "#B1345C"
        case .connectivity: "#00838F"
        case .voiceAssistants: "#3263C3"
        case .people: "#5A87FA"
        case .system: "#301ABE"
        case .tools: "#7A5AA6"
        case .about: "#4A5963"
        }
    }

    /// The integrations one of which has to be loaded for the page to be listed. None for a page
    /// that is always there.
    var components: [String] {
        switch self {
        case .cloud: ["cloud"]
        case .areas: ["zone"]
        case .marketplace: ["marketplace"]
        case .dashboards: ["lovelace"]
        case .people: ["person", "users"]
        // Apps are listed whether or not there is a Supervisor to run them: the frontend only
        // takes the row away once its note about apps was dismissed, which a browser remembers.
        case .devices, .automations, .apps, .connectivity, .voiceAssistants, .system, .tools, .about: []
        }
    }

    /// Whether the page is listed for a server with these integrations: `canShowPage`.
    public func isListed(components loaded: Set<String>) -> Bool {
        components.isEmpty || components.contains(where: loaded.contains)
    }

    /// The groups the first screen of the settings lists, each a card: what the home is made of,
    /// how it is reached, and the system itself. A group with nothing to list is left out.
    ///
    /// Every page is an administrator's: anyone else gets no group at all.
    public static func groups(components: Set<String>, isAdmin: Bool) -> [[ConfigDashboardPage]] {
        guard isAdmin else {
            return []
        }
        let all: [[ConfigDashboardPage]] = [
            [.cloud, .devices, .automations, .areas, .apps, .marketplace, .dashboards],
            [.connectivity, .voiceAssistants],
            [.people, .system, .tools, .about],
        ]
        return all.map { $0.filter { $0.isListed(components: components) } }.filter { !$0.isEmpty }
    }
}
