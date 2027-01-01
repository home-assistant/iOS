#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

// swiftformat:disable hoistAwait hoistTry

/// What an app's page and the installed list ask of the server, and in which order, on the
/// stand-in for a server with the Supervisor.
@MainActor
struct DashboardAppModelTests {
    private let strings = DashboardAppsStrings()

    private func model(_ slug: String, host: DashboardPanelsPreviewHost) async
        -> DashboardAppModel<DashboardPanelsPreviewHost> {
        let model = DashboardAppModel(host: host, slug: slug)
        await model.load()
        return model
    }

    @Test func aRunningAppIsReadWithWhatItUsesAndItsUpdateEntity() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("core_mosquitto", host: host)
        #expect(model.app.value?.name == "Mosquitto broker")
        #expect(model.stats == AppStats(value: DashboardAppsPreviewServer.stats))
        #expect(model.updateEntityId == DashboardAppsPreviewFixtures.updateEntityId)
        #expect(host.appsServer.requests == [.app(slug: "core_mosquitto"), .stats(slug: "core_mosquitto")])
        #expect(!model.isLocked)
    }

    @Test func aStoppedAppIsNotAskedWhatItUses() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("core_configurator", host: host)
        #expect(model.stats == nil)
        #expect(host.appsServer.requests == [.app(slug: "core_configurator")])
    }

    @Test func anAppThatCannotBeReadSaysWhy() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("made_up", host: host)
        if case let .failed(message) = model.app {
            #expect(message == "Error loading app: App made_up does not exist")
        } else {
            Issue.record("The page should have failed")
        }
    }

    @Test func anAppOfTheStoreIsInstalledAndReadAgain() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("core_samba", host: host)
        #expect(model.app.value?.isInstalled == false)
        #expect(model.app.value?.latestVersion == "12.5.0")
        await model.install(strings: strings)
        #expect(host.appsServer.requests.suffix(2) == [.install(slug: "core_samba"), .app(slug: "core_samba")])
        #expect(model.app.value?.isInstalled == true)
        #expect(model.app.value?.version == "12.5.0")
        #expect(model.running == nil)
    }

    @Test func aFailedInstallIsToldWithTheWayToTheSupervisorsLogs() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.failure = (.install(slug: "core_samba"), "Can't pull image")
        let model = await model("core_samba", host: host)
        await model.install(strings: strings)
        #expect(model.notice?.title == "Failed to install app")
        #expect(model.notice?.text == "Can't pull image")
        #expect(model.notice?.offersLogs == true)
        #expect(model.app.value?.isInstalled == false)
    }

    @Test func aStartValidatesTheOptionsFirst() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("core_configurator", host: host)
        await model.start(strings: strings)
        #expect(host.appsServer.requests.suffix(4) == [
            .validateOptions(slug: "core_configurator"), .start(slug: "core_configurator"),
            .app(slug: "core_configurator"), .stats(slug: "core_configurator"),
        ])
        #expect(model.app.value?.isRunning == true)
        #expect(model.running == nil)
    }

    @Test func aStartWithInvalidOptionsIsNotSent() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.optionsValidation = ["message": "Missing option 'x'. Got {}", "valid": false, "pwned": .null]
        let model = await model("core_configurator", host: host)
        await model.start(strings: strings)
        #expect(model.invalidOptions == "Missing option 'x'.")
        #expect(!host.appsServer.requests.contains(.start(slug: "core_configurator")))
        #expect(model.running == nil)
    }

    @Test func aFailedValidationOrStartIsToldUnderItsTitle() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.failure = (.validateOptions(slug: "core_configurator"), "Boom")
        let model = await model("core_configurator", host: host)
        await model.start(strings: strings)
        #expect(model.notice?.title == "Failed to validate app configuration")
        #expect(model.notice?.text == "Boom")
        #expect(!host.appsServer.requests.contains(.start(slug: "core_configurator")))

        host.appsServer.failure = (.start(slug: "core_configurator"), "No image")
        await model.start(strings: strings)
        #expect(model.notice?.title == "Failed to start app")
        #expect(model.notice?.text == "No image")
    }

    @Test func stopAndRestartAreSentAndTheAppReadAgain() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("core_mosquitto", host: host)
        await model.restart(strings: strings)
        #expect(host.appsServer.requests.contains(.restart(slug: "core_mosquitto")))
        await model.stop(strings: strings)
        #expect(host.appsServer.requests.contains(.stop(slug: "core_mosquitto")))
        #expect(model.app.value?.state == .stopped)
        #expect(model.stats == nil)

        host.appsServer.failure = (.rebuild(slug: "core_mosquitto"), "Not a local app")
        await model.rebuild(strings: strings)
        #expect(model.notice?.title == "Failed to rebuild app")
    }

    @Test func anUninstallCarriesTheChoiceAboutTheConfiguration() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("core_mosquitto", host: host)
        await model.uninstall(removesConfiguration: true, strings: strings)
        #expect(host.appsServer.requests.last == .uninstall(slug: "core_mosquitto", removesConfiguration: true))
        #expect(model.isGone)
        #expect(!model.isUninstalling)
        #expect(host.appsServer.apps["core_mosquitto"] == nil)

        let other = await self.model("core_configurator", host: host)
        host.appsServer.failure = (.uninstall(slug: "core_configurator", removesConfiguration: false), "Busy")
        await other.uninstall(removesConfiguration: false, strings: strings)
        #expect(!other.isGone)
        #expect(other.notice?.title == "Failed to uninstall app")
    }

    @Test func aSwitchSendsItsOneSetting() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("core_mosquitto", host: host)
        await model.set(.boot(.manual), strings: strings)
        #expect(host.appsServer.requests.contains(.setOption(slug: "core_mosquitto", .boot(.manual))))
        #expect(model.app.value?.boot == .manual)
        await model.set(.watchdog(false), strings: strings)
        #expect(model.app.value?.hasWatchdog == false)
        await model.set(.autoUpdate(true), strings: strings)
        #expect(model.app.value?.isAutoUpdated == true)
        await model.setProtected(false, strings: strings)
        #expect(host.appsServer.requests.contains(.setProtected(slug: "core_mosquitto", false)))
        #expect(model.app.value?.isProtected == false)

        host.appsServer.failure = (.setOption(slug: "core_mosquitto", .ingressPanel(true)), "Not supported")
        await model.set(.ingressPanel(true), strings: strings)
        #expect(model.error == "Failed to save: Not supported")
    }

    @Test func aSystemManagedAppIsLockedUntilControlIsTaken() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.apps["core_mosquitto"] = host.appsServer.apps["core_mosquitto"]?
            .merging(["system_managed": true])
        let model = await model("core_mosquitto", host: host)
        #expect(model.isLocked)
        await model.stop(strings: strings)
        await model.restart(strings: strings)
        await model.uninstall(removesConfiguration: true, strings: strings)
        await model.set(.watchdog(false), strings: strings)
        await model.setProtected(false, strings: strings)
        #expect(host.appsServer.requests.allSatisfy { !$0.changesServer })
        model.isControlEnabled = true
        #expect(!model.isLocked)
        await model.stop(strings: strings)
        #expect(host.appsServer.requests.contains(.stop(slug: "core_mosquitto")))
    }

    @Test func theChangelogIsCutToTheNewerVersions() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("core_mosquitto", host: host)
        let changelog = await model.changelog(strings: strings)
        #expect(changelog?.contains("6.5.2") == true)
        #expect(changelog?.contains("Improve the health check") == false)
        host.appsServer.failure = (.changelog(slug: "core_mosquitto"), "Not found")
        #expect(await model.changelog(strings: strings) == nil)
        #expect(model.notice?.title == "Failed to get changelog")
    }

    @Test func theEventsChangeTheAppShown() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.events = [
            ["event": "addon", "slug": "core_configurator", "state": "started"],
            ["event": "addon", "slug": "core_mosquitto", "state": "stopped"],
            ["event": "job", "data": ["name": "addon_manager_update", "reference": "core_mosquitto", "done": true]],
        ]
        let model = await model("core_mosquitto", host: host)
        await model.listen()
        // The event's state stays over the answer read after the job: events are never older.
        #expect(model.app.value?.state == .stopped)
        #expect(host.appsServer.requests.filter { $0 == .app(slug: "core_mosquitto") }.count == 2)
    }

    @Test func theInterfaceOpensThroughTheServerOrAtTheAppsAddress() async {
        let host = DashboardAppsPreviewFixtures.host()
        var asked: [DashboardActionRequest] = []
        host.context.perform = { asked.append($0) }
        host.appsServer.apps["core_configurator"] = host.appsServer.apps["core_configurator"]?
            .merging(["state": "started"])
        await model("core_configurator", host: host).openInterface()
        // An app that serves its own page is opened at the server's host: the stand-in has none.
        host.appsServer.apps["local_legacy"] = host.appsServer.apps["local_legacy"]?.merging(["state": "started"])
        await model("local_legacy", host: host).openInterface()
        // A stopped app has no interface to open.
        await model("a0d7b954_ssh", host: host).openInterface()
        host.appsServer.apps["a0d7b954_ssh"] = host.appsServer.apps["a0d7b954_ssh"]?.merging(["state": "stopped"])
        await model("a0d7b954_ssh", host: host).openInterface()
        #expect(asked.count == 2)
        if case let .navigate(path, _) = asked.first {
            #expect(path == "/app/core_configurator")
        } else {
            Issue.record("An app with ingress opens through the server")
        }
    }

    @Test func thePagesAreForAdministratorsOfAServerWithTheSupervisor() {
        let host = DashboardAppsPreviewFixtures.host()
        #expect(host.hasApps)
        #expect(
            !DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context).hasApps
                || DashboardConfigPreviewFixtures.hass.components.contains("hassio")
        )
    }

    @Test func theWordsAreTheFrontends() {
        #expect(strings.caption == "Apps")
        #expect(strings.installedSearch(1) == "Search 1 app")
        #expect(strings.installedSearch(4) == "Search 4 apps")
        #expect(strings.storeUpdatesAvailable(1) == "1 app update available")
        #expect(strings.storeUpdatesAvailable(3) == "3 app updates available")
        #expect(strings.dashboardCurrentVersion("1.2.3") == "Current version: 1.2.3")
        #expect(strings.dashboardUpdateAvailableDescription("A", "2", "1") == "A 2 is available. You are running 1.")
        #expect(strings.dashboardVisitAppPage("X") == "Visit X page for more details.")
    }
}
#endif
