#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI
import Testing

/// Draws the Apps pages on the fixture host, in light and dark. Recorded as the other pages are:
/// on an iPhone 17 simulator running iOS 27.2.
@Suite(.serialized)
@MainActor
struct AppsSnapshotTests {
    init() {
        IntegrationsSnapshot.setUp()
    }

    private func view(_ page: some View, host: DashboardPanelsPreviewHost) -> some View {
        NavigationStack {
            page
        }
        .appsDestination(host: host)
        .environmentObject(host.context)
    }

    private func assert(_ route: AppsRoute, host: DashboardPanelsPreviewHost, named name: String, height: CGFloat = 874)
        async {
        await IntegrationsSnapshot.assert(
            view(AppsRouteView(route: route, host: host), host: host),
            suite: "AppsSnapshotTests",
            named: name,
            size: CGSize(width: 402, height: height)
        )
    }

    private func app(_ slug: String) -> AppsRoute {
        .app(slug: slug, tab: .info, isFromStore: false)
    }

    // MARK: Installed apps

    @Test func installed() async {
        await assert(.installed, host: DashboardAppsPreviewFixtures.host(), named: "installed", height: 1000)
    }

    @Test func installedWhileAnAppIsUninstalled() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.jobs = ["jobs": [
            ["name": "addon_manager_uninstall", "reference": "core_configurator", "done": false, "child_jobs": []],
        ]]
        await assert(.installed, host: host, named: "installed-uninstalling", height: 1000)
    }

    @Test func installedWithNoApps() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.apps = [:]
        await assert(.installed, host: host, named: "installed-empty")
    }

    @Test func installedThatCouldNotBeRead() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.failure = (.apps, "Supervisor is not reachable")
        await assert(.installed, host: host, named: "installed-failed")
    }

    // MARK: An app

    @Test func appRunningWithAnUpdate() async {
        let host = DashboardAppsPreviewFixtures.host()
        await assert(app("core_mosquitto"), host: host, named: "app-running", height: 1500)
    }

    @Test func appStoppedWithIngress() async {
        await assert(
            app("core_configurator"),
            host: DashboardAppsPreviewFixtures.host(),
            named: "app-stopped",
            height: 1200
        )
    }

    @Test func appWithoutProtection() async {
        let host = DashboardAppsPreviewFixtures.host()
        await assert(app("a0d7b954_ssh"), host: host, named: "app-unprotected", height: 1700)
    }

    @Test func appBuiltLocallyInError() async {
        let host = DashboardAppsPreviewFixtures.host()
        await assert(app("local_legacy"), host: host, named: "app-local-error", height: 1200)
    }

    @Test func appManagedByTheSystem() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.apps["core_mosquitto"] = host.appsServer.apps["core_mosquitto"]?
            .merging(["system_managed": true, "system_managed_config_entry": "01ABC"])
        await assert(app("core_mosquitto"), host: host, named: "app-system-managed", height: 1600)
    }

    @Test func appThatDoesNotExist() async {
        await assert(app("made_up"), host: DashboardAppsPreviewFixtures.host(), named: "app-failed")
    }

    // MARK: The store

    @Test func store() async {
        await assert(.available, host: DashboardAppsPreviewFixtures.host(), named: "store", height: 1500)
    }

    @Test func storeThatCouldNotBeRead() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.failure = (.store, "Supervisor is not reachable")
        await assert(.available, host: host, named: "store-failed")
    }

    @Test func appOfTheStoreToInstall() async {
        await assert(
            .app(slug: "core_samba", tab: .info, isFromStore: true),
            host: DashboardAppsPreviewFixtures.host(),
            named: "app-to-install"
        )
    }

    @Test func appOfTheStoreThatCannotBeInstalledHere() async {
        await assert(
            .app(slug: "a0d7b954_grafana", tab: .info, isFromStore: true),
            host: DashboardAppsPreviewFixtures.host(),
            named: "app-not-available"
        )
    }

    // MARK: An app's other tabs

    @Test func documentation() async {
        await assert(
            .app(slug: "core_mosquitto", tab: .documentation, isFromStore: false),
            host: DashboardAppsPreviewFixtures.host(),
            named: "documentation"
        )
    }

    @Test func documentationThatCouldNotBeRead() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.failure = (.documentation(slug: "core_mosquitto"), "App has no documentation")
        await assert(
            .app(slug: "core_mosquitto", tab: .documentation, isFromStore: false),
            host: host,
            named: "documentation-failed"
        )
    }

    @Test func configurationAsAFormWithPortsAndAudio() async {
        await assert(
            .app(slug: "core_mosquitto", tab: .configuration, isFromStore: false),
            host: DashboardAppsPreviewFixtures.host(),
            named: "configuration",
            height: 1900
        )
    }

    @Test func configurationAsText() async {
        await assert(
            .app(slug: "local_legacy", tab: .configuration, isFromStore: false),
            host: DashboardAppsPreviewFixtures.host(),
            named: "configuration-text"
        )
    }

    @Test func configurationOfAnAppWithNothingToSet() async {
        await assert(
            .app(slug: "core_configurator", tab: .configuration, isFromStore: false),
            host: DashboardAppsPreviewFixtures.host(),
            named: "configuration-none"
        )
    }

    // MARK: Repositories, registries and the note without the Supervisor

    @Test func repositories() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.repositories = .array((DashboardAppsPreviewServer.repositories.arrayValue ?? []) + [
            [
                "slug": "used",
                "name": "Someone's apps",
                "maintainer": "Someone <someone@example.com>",
                "source": "https://github.com/someone/apps",
                "url": "https://github.com/someone/apps",
            ],
        ])
        host.appsServer.apps["used_tool"] = ["slug": "used_tool", "name": "Tool", "repository": "used"]
        await assert(.repositories, host: host, named: "repositories")
    }

    @Test func repositoriesWithNoneAdded() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.repositories = []
        await assert(.repositories, host: host, named: "repositories-empty")
    }

    @Test func repositoriesThatCouldNotBeRead() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.failure = (.repositories, "Supervisor is not running")
        await assert(.repositories, host: host, named: "repositories-failed")
    }

    @Test func registries() async {
        await assert(.registries, host: DashboardAppsPreviewFixtures.host(), named: "registries")
    }

    @Test func registriesWithNone() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.registries = ["registries": [:]]
        await assert(.registries, host: host, named: "registries-empty")
    }

    @Test func addSheets() async {
        await IntegrationsSnapshot.assert(
            AppRepositoryAddSheet { _ in nil },
            suite: "AppsSnapshotTests",
            named: "repository-add-sheet",
            size: CGSize(width: 402, height: 437)
        )
        await IntegrationsSnapshot.assert(
            AppRegistryAddSheet { _ in nil },
            suite: "AppsSnapshotTests",
            named: "registry-add-sheet",
            size: CGSize(width: 402, height: 600)
        )
    }

    @Test func information() async {
        await assert(.info, host: DashboardAppsPreviewFixtures.host(), named: "information")
    }

    @Test func uninstallSheet() async {
        await IntegrationsSnapshot.assert(
            AppUninstallSheet(name: "Mosquitto broker") { _ in },
            suite: "AppsSnapshotTests",
            named: "uninstall-sheet",
            size: CGSize(width: 402, height: 437)
        )
    }

    @Test func changelogSheet() async {
        let app = DashboardAppsPreviewServer.app("core_mosquitto")
        await IntegrationsSnapshot.assert(
            AppChangelogSheet(changelog: app.changelog(from: DashboardAppsPreviewServer.changelog)),
            suite: "AppsSnapshotTests",
            named: "changelog-sheet",
            size: CGSize(width: 402, height: 437)
        )
    }
}
#endif
