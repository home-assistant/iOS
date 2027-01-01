import HADashboardUIKit

/// What the network page read from the server, a part for each of its sections; a part the
/// server does not have (no Supervisor, an integration that is not loaded) is left out.
struct DashboardNetworkSettings: Equatable {
    var hasSupervisor: Bool
    /// Whether any of the discovery browsers' integrations is loaded.
    var hasBrowsers: Bool
    var hostname: String?
    var interfaces: [SupervisorNetworkInterface] = []
    var urls: NetworkURLForm?
    var http: HTTPConfigState?
    var adapters: NetworkAdaptersSelection?
}
