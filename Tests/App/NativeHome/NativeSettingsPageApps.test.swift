import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The Apps pages' addresses as the app reads them: the installed apps and an app's page are the
/// kit's pages on a server that has the Supervisor, pushed by their own routes; without the
/// Supervisor an app has no page, and every address of the list's is the kit's note about apps.
@MainActor
struct NativeSettingsPageAppsTests {
    private static let ssh = AppsRoute.app(slug: "core_ssh", tab: .info, isFromStore: false)

    @Test(arguments: [
        ("/config/apps", AppsRoute.installed),
        ("/config/apps/installed", .installed),
        ("/config/apps/available", .available),
        ("/config/apps/repositories", .repositories),
        ("/config/apps/registries", .registries),
        ("/config/apps/info", .info),
        (
            "/config/apps/available?repository_url=https%3A%2F%2Fexample.com%2Fapps",
            .addRepository(url: "https://example.com/apps")
        ),
        (
            "/config/app/a0d7b954_ssh?repository_url=https%3A%2F%2Fexample.com%2Fapps",
            .appOfRepository(slug: "a0d7b954_ssh", repositoryURL: "https://example.com/apps")
        ),
        ("/config/app/core_ssh", ssh),
        ("/config/app/core_ssh/info", ssh),
        ("/config/app/core_ssh/info?store=true", .app(slug: "core_ssh", tab: .info, isFromStore: true)),
        ("/config/app/a0d7b954_ssh/info", .app(slug: "a0d7b954_ssh", tab: .info, isFromStore: false)),
        ("/config/app/core_ssh/documentation", .app(slug: "core_ssh", tab: .documentation, isFromStore: false)),
        ("/config/app/core_ssh/documentation#setup", .app(slug: "core_ssh", tab: .documentation, isFromStore: false)),
        ("/config/app/core_ssh/info?store=true#top", .app(slug: "core_ssh", tab: .info, isFromStore: true)),
        ("/config/app/core_ssh/config", .app(slug: "core_ssh", tab: .configuration, isFromStore: false)),
    ])
    func anAppsAddressIsTheKitsPage(address: String, route: AppsRoute) {
        #expect(NativeSettingsPage(address: address) == .apps(route))
        #expect(NativeSettingsPage(address: address, loadedComponents: ["hassio", "zha"]) == .apps(route))
        #expect(NativeSettingsPage(route: NativeSettingsPage.apps(route).route) == .apps(route))
    }

    /// Apps are the Supervisor's: a server without it has the page of none.
    @Test(arguments: [
        "/config/app/core_ssh/info", "/config/app/core_ssh/config",
        "/config/app/core_ssh?repository_url=https%3A%2F%2Fexample.com",
    ])
    func withoutTheSupervisorAnAppsAddressIsNoPage(address: String) {
        #expect(NativeSettingsPage(address: address, loadedComponents: ["zha", "lovelace"]) == nil)
        #expect(NativeSettingsPage(address: address, loadedComponents: []) == nil)
        #expect(NativeSettingsPage.supervisorComponent == "hassio")
    }

    @Test func onlyTheAppsPagesAskForTheSupervisor() {
        #expect(NativeSettingsPage.apps(.installed).isOffered(loadedComponents: ["hassio"]))
        #expect(!NativeSettingsPage.apps(Self.ssh).isOffered(loadedComponents: ["zha"]))
        // A caller that does not say what the server runs has checked.
        #expect(NativeSettingsPage.apps(.installed).isOffered(loadedComponents: nil))
        #expect(NativeSettingsPage.registries(.labels).isOffered(loadedComponents: []))
        #expect(NativeSettingsPage.integrations(.connectivity).isOffered(loadedComponents: []))
    }

    /// The list's addresses, whichever of them, are the note that says why there are no apps on a
    /// server without the Supervisor. One that has not said yet what it runs has no page for them.
    @Test(arguments: [
        "/config/apps", "/config/apps/installed", "/config/apps/available", "/config/apps/repositories",
        "/config/apps/registries", "/config/apps/info",
    ])
    func withoutTheSupervisorTheListsAddressIsTheNoteAboutApps(address: String) throws {
        let route = try #require(AppsRoute(address: address))
        #expect(NativeSettingsPage(address: address, loadedComponents: ["zha", "lovelace"]) == .apps(route))
        #expect(route.resolved(hasSupervisor: false) == .info)
        #expect(NativeSettingsPage(address: address, loadedComponents: []) == nil)
    }

    /// An app's log is the logs page, reading the app's log, as the frontend's tab is the same
    /// log card: with the search its address carries, and only on a server with the Supervisor.
    @Test func anAppsLogIsTheLogsPageForTheApp() throws {
        let logs = try #require(SystemPagesRoute(address: "/config/logs?provider=core_ssh"))
        #expect(NativeSettingsPage(address: "/config/app/core_ssh/logs") == .system(logs))
        #expect(NativeSettingsPage(address: "/config/app/core_ssh/logs", loadedComponents: ["hassio"]) == .system(logs))
        #expect(NativeSettingsPage(address: "/config/app/core_ssh/logs", loadedComponents: ["zha"]) == nil)
        #expect(
            NativeSettingsPage.appLogs(at: "/config/app/core_ssh/logs?search=error")
                == SystemPagesRoute(address: "/config/logs?provider=core_ssh&search=error")
        )
        #expect(NativeSettingsPage(address: "/config/app/core_ssh/logs#tail") == .system(logs))
        #expect(
            NativeSettingsPage.appLogs(at: "/config/app/core_ssh/logs?search=error#tail")
                == SystemPagesRoute(address: "/config/logs?provider=core_ssh&search=error")
        )
        #expect(NativeSettingsPage.appLogs(at: "/config/app/core_ssh/info") == nil)
        #expect(NativeSettingsPage.appLogs(at: "/config/logs") == nil)
        // The kit's own row leads to the logs page by its address.
        #expect(NativeSettingsPage(address: AppsRoute.logsAddress(slug: "core_ssh")) == .system(logs))
        // In a stack it is the logs page's route, not one of the Apps'.
        #expect(NativeSettingsPage(route: NativeSettingsPage.appsRoutePrefix + "/config/app/core_ssh/logs") == nil)
    }

    @Test(arguments: ["/config/app", "/config/appsx", "/app/core_ssh", "/hassio/ingress/core_ssh", "/hassio"])
    func anyOtherAddressIsNoAppsPage(address: String) {
        if case .apps = NativeSettingsPage(address: address) {
            Issue.record("\(address) is no page of the Apps")
        }
    }

    /// The app's own table has no page for them, nor had: the kit's are the only ones.
    @Test func theAppsTableHasNoAppsPageOfItsOwn() {
        #expect(NativeConfigPage(address: "/config/apps") == nil)
        #expect(NativeConfigPage(address: "/config/app/core_ssh/info") == nil)
    }

    @Test func anAppsPageIsPushedByItsOwnRoute() {
        let page = NativeSettingsPage.apps(Self.ssh)
        #expect(page.address == "/config/app/core_ssh/info")
        #expect(page.route == "apps:/config/app/core_ssh/info")
        #expect(NativeSettingsPage.appsRoutePrefix == "apps:")
        #expect(NativeSettingsPage(route: page.route) == page)
        #expect(NativeSettingsPage(route: "apps:/config/apps/installed") == .apps(.installed))
        #expect(NativeSettingsPage(route: "apps:/config/zha") == nil)
        #expect(page.hashValue == NativeSettingsPage.apps(Self.ssh).hashValue)
        #expect(page != .apps(.installed))
        #expect(page.needsTheSheetsWayOut)
        let pages: Set<NativeSettingsPage> = [
            .apps(.installed), .apps(.installed), .apps(Self.ssh),
            .apps(.app(slug: "core_ssh", tab: .info, isFromStore: true)),
        ]
        #expect(pages.count == 3)
    }

    // MARK: - The settings and the search

    private func hass(isAdmin: Bool, components: Set<String>) -> HomeAssistantSnapshot {
        HomeAssistantSnapshot(components: components, user: DashboardUser(id: "u", isAdmin: isAdmin))
    }

    @Test func theSettingsListTheAppsOnlyOnAServerWithTheSupervisor() {
        #expect(ConfigDashboardPage.apps.path == "/config/apps")
        let with = NativeSettingsPage.listedGroups(components: ["hassio", "lovelace"], isAdmin: true)
        #expect(with.joined().contains(.apps))
        #expect(with == ConfigDashboardPage.groups(components: ["hassio", "lovelace"], isAdmin: true))
        let without = NativeSettingsPage.listedGroups(components: ["lovelace"], isAdmin: true)
        #expect(!without.joined().contains(.apps))
        // Nothing else is taken away.
        #expect(
            without.joined().count == ConfigDashboardPage.groups(components: ["lovelace"], isAdmin: true)
                .joined().count - 1
        )
        #expect(NativeSettingsPage.listedGroups(components: ["hassio"], isAdmin: false).isEmpty)
        #expect(
            SettingsView.homeAssistantPageGroups(hass: hass(isAdmin: true, components: ["hassio"])).joined()
                .contains(.apps)
        )
        #expect(
            !SettingsView.homeAssistantPageGroups(hass: hass(isAdmin: true, components: [])).joined()
                .contains(.apps)
        )
        #expect(SettingsView.homeAssistantPageGroups(hass: nil).isEmpty)
    }

    @Test func theSettingsRowAndTheSearchLeadToTheInstalledApps() throws {
        #expect(NativeSettingsPage(address: ConfigDashboardPage.apps.path) == .apps(.installed))
        let admin = NativeHomeSearchSettings.items(hass: hass(isAdmin: true, components: ["hassio"]))
        let found = try #require(admin.first { $0.title == ConfigDashboardPage.apps.title })
        #expect(found.kind == .setting)
        #expect(found.target == .setting("home_assistant." + ConfigDashboardPage.apps.rawValue))
        #expect(
            NativeHomeSearchSettings.homeAssistantPage("home_assistant." + ConfigDashboardPage.apps.rawValue)
                .flatMap { NativeSettingsPage(address: $0.path) } == .apps(.installed)
        )
        // Not without the Supervisor, and not for anybody else.
        let noSupervisor = NativeHomeSearchSettings.items(hass: hass(isAdmin: true, components: ["lovelace"]))
        #expect(!noSupervisor.contains { $0.title == ConfigDashboardPage.apps.title })
        let anyone = NativeHomeSearchSettings.items(hass: hass(isAdmin: false, components: ["hassio"]))
        #expect(!anyone.contains { $0.title == ConfigDashboardPage.apps.title })
    }
}
