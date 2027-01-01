import Foundation
import Shared

/// A page of Home Assistant's settings the app draws, pushed over the screen it was opened from:
/// one of the registries' pages (the areas, labels, people, zones, users, a device, an integration,
/// a helper's form) or of the system's (the backups, the logs, the network, the developer tools,
/// the discovery browsers) or of the dashboards' (the dashboards, their resources, the energy
/// configuration), which the kit reads from the address in full, its ids and its query, or one of
/// the app's own table.
///
/// The automation, script and scene editors, the traces and the blueprints are pages of the kit's
/// too, read from the address in full: a new automation's query says what it starts with, and a
/// blueprint's path has slashes of its own.
///
/// The voice assistants' pages are the kit's as well, read from the address in full: which
/// assistants the exposed entities are shown for and which pipeline is run are in its query.
///
/// The connectivity list and the integrations' panels (Zigbee, Z-Wave, Matter, Thread, Bluetooth,
/// MQTT, infrared, radio frequency, Modbus) are the kit's too, read from the address in full: a
/// Z-Wave or a Thread page reads which network it is of from the query (`?config_entry=`).
///
/// The Apps pages (the Supervisor's installed apps and an app's page) are the kit's as well, on a
/// server that has the Supervisor: without it their addresses are no page of the app's.
enum NativeSettingsPage: Hashable {
    case registries(RegistriesRoute)
    case system(SystemPagesRoute)
    case automations(AutomationsRoute)
    case voice(VoiceRoute)
    case config(NativeConfigPage)
    /// The dashboards and their resources, and the energy configuration with its editors.
    case dashboards(DashboardsRoute)
    /// The connectivity list and the integrations' panels.
    case integrations(IntegrationsRoute)
    /// The Supervisor's apps: the installed ones, and an app's page.
    case apps(AppsRoute)
    /// The Marketplace: its lists, a repository and the custom repositories.
    case marketplace(MarketplaceRoute)

    /// What a registries' page starts with as an element of a native stack's path, as a page of
    /// the app's table starts with `config:`.
    static let registriesRoutePrefix = "registries:"
    /// What a system's page starts with as an element of a native stack's path.
    static let systemRoutePrefix = "system:"
    /// What a page of the dashboards' settings starts with as an element of a native stack's path.
    static let dashboardsRoutePrefix = "dashboards:"

    /// What an editor's, a trace's or the blueprints' page starts with as an element of a native
    /// stack's path.
    static let automationsRoutePrefix = "automations:"

    /// What a voice assistants' page starts with as an element of a native stack's path.
    static let voiceRoutePrefix = "voice:"

    /// What a page of the connectivity list or of an integration's panel starts with as an element
    /// of a native stack's path.
    static let integrationsRoutePrefix = "integrations:"

    /// What an Apps page starts with as an element of a native stack's path.
    static let appsRoutePrefix = "apps:"

    /// What a Marketplace page starts with as an element of a native stack's path.
    static let marketplaceRoutePrefix = "marketplace:"

    /// The integration a server runs when it has the Supervisor, without which there are no apps.
    static let supervisorComponent = "hassio"

    /// Addresses the frontend also opens a kit's page at, by the one the kit reads: the
    /// integrations to add, and performing an action from when it was calling a service.
    private static let aliases = [
        "/config/integrations/add": "/config/integrations/dashboard/add",
        "/developer-tools/service": "/config/tools/action",
        "/config/developer-tools/service": "/config/tools/action",
        "/config/tools/service": "/config/tools/action",
    ]

    /// The page an address is, its query included: a registries' page reads it (`?domain=`), as a
    /// system's does (`?search=`, `?provider=`, `?dialog=system-health`). The kit's pages are
    /// asked before the app's table, whose older pages they take the place of.
    ///
    /// The address is first taken where the frontend would end on from it
    /// (``resolved(_:loadedComponents:)``): a page that is only known by the address as it came
    /// is still found by it.
    init?(address: String, loadedComponents: Set<String>? = nil) {
        let resolved = Self.resolved(address, loadedComponents: loadedComponents)
        // An app's log is the logs page, for the app: the frontend's tab is the same log card.
        if let logs = Self.appLogs(at: resolved) {
            guard loadedComponents?.contains(Self.supervisorComponent) ?? true else {
                return nil
            }
            self = .system(logs)
            return
        }
        guard let page = Self.page(at: resolved) ?? (resolved == address ? nil : Self.page(at: address)),
              page.isOffered(loadedComponents: loadedComponents) else {
            return nil
        }
        self = page
    }

    /// Whether a server that runs these integrations has the page: an app's page is a server's with
    /// the Supervisor. The list's addresses are any server's, as the frontend's are: without the
    /// Supervisor the kit draws the note that says why there are no apps for each of them. A
    /// server that has not said yet what it runs has none, and a caller that does not say is taken
    /// to have checked.
    func isOffered(loadedComponents: Set<String>?) -> Bool {
        guard case let .apps(route) = self, let loadedComponents else {
            return true
        }
        guard !loadedComponents.contains(Self.supervisorComponent) else {
            return true
        }
        return !loadedComponents.isEmpty && route.resolved(hasSupervisor: false) == .info
    }

    private static func page(at address: String) -> NativeSettingsPage? {
        let canonical = canonical(address)
        if let route = RegistriesRoute(address: canonical) {
            return .registries(route)
        } else if let route = SystemPagesRoute(address: canonical) {
            return .system(route)
        } else if let route = DashboardsRoute(address: canonical), route.requiresAdmin {
            // The profile's pages and a My link are not settings: the router opens those.
            return .dashboards(route)
        } else if let route = AutomationsRoute(address: address) {
            return .automations(route)
        } else if let route = voiceRoute(address: address) {
            return .voice(route)
        } else if let route = integrationsRoute(address: address) {
            return .integrations(route)
        } else if let route = appsRoute(address: address) {
            return .apps(route)
        } else if let route = MarketplaceRoute(address: withoutFragment(address)) {
            return .marketplace(route)
        } else if let page = NativeConfigPage(address: address) {
            return .config(page)
        }
        return nil
    }

    /// The address the frontend ends on from an address, by its own redirects and older spellings
    /// (`/config/lovelace`, `/config/tools/service`, `/developer-tools/event`), with what the
    /// server runs deciding where one of them leads. The developer tools' own address stays: the
    /// frontend opens its first tab there, and the app lists the tabs.
    static func resolved(_ address: String, loadedComponents: Set<String>? = nil) -> String {
        if NativeConfigPage(address: address) == .tools {
            return address
        }
        return FrontendAddressResolver.resolve(address, loadedComponents: loadedComponents)
    }

    /// The page a route of a native stack names. A route that starts as one of the kit's pages does
    /// is that kind of page or none.
    init?(route: String) {
        let prefix = Self.kitRoutePrefixes.first(where: route.hasPrefix) ?? ""
        guard let page = Self.page(prefix: prefix, address: String(route.dropFirst(prefix.count))) else {
            return nil
        }
        self = page
    }

    private static let kitRoutePrefixes = [
        registriesRoutePrefix, systemRoutePrefix, dashboardsRoutePrefix, automationsRoutePrefix, voiceRoutePrefix,
        integrationsRoutePrefix, appsRoutePrefix, marketplaceRoutePrefix,
    ]

    /// The page of a route without its prefix, which is empty for a route of the app's own table.
    private static func page(prefix: String, address: String) -> NativeSettingsPage? {
        switch prefix {
        case registriesRoutePrefix:
            RegistriesRoute(address: address).map(NativeSettingsPage.registries)
        case systemRoutePrefix:
            SystemPagesRoute(address: address).map(NativeSettingsPage.system)
        case dashboardsRoutePrefix:
            DashboardsRoute(address: address).flatMap { $0.requiresAdmin ? .dashboards($0) : nil }
        case automationsRoutePrefix:
            AutomationsRoute(address: address).map(NativeSettingsPage.automations)
        case voiceRoutePrefix:
            voiceRoute(address: address).map(NativeSettingsPage.voice)
        case integrationsRoutePrefix:
            integrationsRoute(address: address).map(NativeSettingsPage.integrations)
        case appsRoutePrefix:
            appsRoute(address: address).map(NativeSettingsPage.apps)
        case marketplaceRoutePrefix:
            MarketplaceRoute(address: address).map(NativeSettingsPage.marketplace)
        default:
            NativeConfigPage(route: address).map(NativeSettingsPage.config)
        }
    }

    /// The page's address on the server, with the query it reads.
    // periphery:ignore - the tests read it, to check that an address and its page lead to each other
    var address: String {
        switch self {
        case let .registries(route): route.address
        case let .system(route): route.address
        case let .automations(route): route.address
        case let .voice(route): route.address
        case let .config(page): page.address
        case let .dashboards(route): route.address
        case let .integrations(route): route.address
        case let .apps(route): route.address
        case let .marketplace(route): route.address
        }
    }

    /// The page as an element of a native stack's path, told apart from the dashboards' views by
    /// its prefix.
    var route: String {
        switch self {
        case let .registries(route): Self.registriesRoutePrefix + route.address
        case let .system(route): Self.systemRoutePrefix + route.address
        case let .automations(route): Self.automationsRoutePrefix + route.address
        case let .voice(route): Self.voiceRoutePrefix + route.address
        case let .config(page): page.route
        case let .dashboards(route): Self.dashboardsRoutePrefix + route.address
        case let .integrations(route): Self.integrationsRoutePrefix + route.address
        case let .apps(route): Self.appsRoutePrefix + route.address
        case let .marketplace(route): Self.marketplaceRoutePrefix + route.address
        }
    }

    /// Whether the page, at the root of a sheet, is given the sheet's close button: the pages draw
    /// no way out of their own there, but for a registries' editor, and an automation's, script's or
    /// scene's, which asks before what was changed is lost.
    var needsTheSheetsWayOut: Bool {
        switch self {
        case let .registries(route): !route.isEditor
        default: !isAutomationEditor
        }
    }

    /// Whether the page is the editor of an automation, a script or a scene, which is shown over
    /// the whole screen.
    var isAutomationEditor: Bool {
        switch self {
        case .automations(.automationEditor), .automations(.scriptEditor), .automations(.sceneEditor): true
        default: false
        }
    }

    /// A page is told from another by what it is in a stack's path: a system's route is told apart
    /// by its address, and the kit's routes of the editors compare, and are not hashed.
    func hash(into hasher: inout Hasher) {
        hasher.combine(route)
    }

    /// The voice assistants' page an address is, with its query and without what follows a `#`.
    /// Home Assistant Cloud's addresses are among them.
    private static func voiceRoute(address: String) -> VoiceRoute? {
        VoiceRoute(address: withoutFragment(address))
    }

    /// The page of the connectivity list or of an integration's panel an address is, with the query
    /// it reads. LoRaWAN's and the serial ports' addresses are the kit's to read too, but it draws
    /// no page for them yet: they are no page of the app's either.
    private static func integrationsRoute(address: String) -> IntegrationsRoute? {
        guard let route = IntegrationsRoute(address: address) else {
            return nil
        }
        switch route {
        case .lorawan, .serial:
            return nil
        default:
            return route
        }
    }

    /// The groups of pages the settings list for a server and its user: the frontend's, without the
    /// Apps on a server that has no Supervisor, where the frontend's row only leads to a note
    /// about what apps are, which stays reachable by its address.
    static func listedGroups(components: Set<String>, isAdmin: Bool) -> [[ConfigDashboardPage]] {
        ConfigDashboardPage.groups(components: components, isAdmin: isAdmin)
            .map { $0.filter { $0 != .apps || components.contains(supervisorComponent) } }
            .filter { !$0.isEmpty }
    }

    /// The logs page an app's log address (`/config/app/<slug>/logs[?search=]`) leads to: the
    /// system's, reading the app's log (`?provider=<slug>`), with the search the address carries.
    static func appLogs(at address: String) -> SystemPagesRoute? {
        let address = withoutFragment(address)
        guard case let .app(slug, .logs, _)? = AppsRoute(address: address) else {
            return nil
        }
        let query = address.split(separator: "?", maxSplits: 1).dropFirst().first.map(String.init) ?? ""
        let search = query.split(separator: "&").first { $0.hasPrefix("search=") }.map { "&" + $0 } ?? ""
        return SystemPagesRoute(address: AppsRoute.logsAddress(slug: slug) + search)
    }

    /// The Apps page an address is, with the query it reads. An app's log is the logs page's
    /// (``appLogs(at:)``), and no page of these.
    private static func appsRoute(address: String) -> AppsRoute? {
        guard let route = AppsRoute(address: withoutFragment(address)), route.hasPage else {
            return nil
        }
        return route
    }

    /// An address without its `#fragment`, which the kit would read as part of its last component.
    private static func withoutFragment(_ address: String) -> String {
        String(address[..<(address.firstIndex(of: "#") ?? address.endIndex)])
    }

    /// An address with its path as the kit reads it, and its query as it came.
    private static func canonical(_ address: String) -> String {
        let end = address.firstIndex { $0 == "?" || $0 == "#" } ?? address.endIndex
        let path = address[..<end]
        // The kit reads its own addresses with or without a slash at their end.
        let name = path.hasSuffix("/") ? path.dropLast() : path
        return (aliases[String(name)] ?? String(path)) + address[end...]
    }
}
