import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The automation, script and scene editors, the traces and the blueprints are found by their
/// address in full (a new automation's query, a blueprint's path with its slashes), come back from
/// their route of a native stack, and are pushed for an administrator from a tap, a link, an
/// entity's details and the search.
@MainActor
struct NativeSettingsPageAutomationsTests {
    @Test(arguments: [
        ("/config/automation/edit/1700000000001", AutomationsRoute.automationEditor(id: "1700000000001")),
        ("/config/automation/edit/new", .automationEditor(id: nil)),
        ("/config/automation/edit/new?expanded=1", .automationEditor(id: nil, isExpanded: true)),
        ("/config/automation/show/automation.morning", .automationShow(entityId: "automation.morning")),
        ("/config/automation/trace/1700000000001", .automationTrace(id: "1700000000001")),
        ("/config/automation/trace/1700000000001?run_id=r1", .automationTrace(id: "1700000000001", runId: "r1")),
        ("/config/script/edit/good_night", .scriptEditor(id: "good_night")),
        ("/config/script/edit/new", .scriptEditor(id: nil)),
        ("/config/script/show/script.good_night", .scriptShow(entityId: "script.good_night")),
        ("/config/script/trace/good_night?run_id=r2", .scriptTrace(id: "good_night", runId: "r2")),
        ("/config/scene/edit/1700000000002", .sceneEditor(id: "1700000000002")),
        ("/config/scene/edit/new", .sceneEditor(id: nil)),
        ("/config/blueprint", .blueprints),
        ("/config/blueprint/dashboard", .blueprints),
        ("/config/blueprint/dashboard/import", .blueprintImport(url: nil)),
        (
            "/config/blueprint/dashboard/import?blueprint_url=https%3A%2F%2Fexample.com%2Fmotion.yaml",
            .blueprintImport(url: "https://example.com/motion.yaml")
        ),
        (
            "/config/blueprint/edit/homeassistant/motion_light.yaml",
            .blueprintEditor(path: "homeassistant/motion_light.yaml")
        ),
    ])
    func anEditorsAddressIsTheKitsPageWithItsIdsAndQuery(address: String, route: AutomationsRoute) {
        #expect(NativeSettingsPage(address: address) == .automations(route))
    }

    /// What a new automation starts with is in its query, which the page reads.
    @Test func aNewAutomationKeepsWhatItStartsWith() throws {
        let address = "/config/automation/edit/new?add_automation_element=trigger&target_entity_id=light.ceiling"
        let page = try #require(NativeSettingsPage(address: address))
        guard case let .automations(.automationEditor(id, _, add)) = page else {
            Issue.record("Expected a new automation's editor, got \(page)")
            return
        }
        #expect(id == nil)
        #expect(add != nil)
        // And it is still there when the page comes back from the stack's path.
        #expect(NativeSettingsPage(route: page.route) == page)
        #expect(page.route.contains("target_entity_id=light.ceiling"))
    }

    /// The lists stay the app's own pages.
    @Test(arguments: [
        ("/config/automation", NativeConfigPage.automations),
        ("/config/automation/dashboard", .automations),
        ("/config/automation/dashboard?historyBack=1", .automations),
        ("/config/script/dashboard", .scripts),
        ("/config/scene/dashboard", .scenes),
        (
            "/config/automation/dashboard?blueprint=homeassistant%2Fmotion_light.yaml",
            .automationsUsing(blueprint: "homeassistant/motion_light.yaml")
        ),
        ("/config/script/dashboard/?blueprint=a.yaml", .scriptsUsing(blueprint: "a.yaml")),
    ])
    func theListsAreStillTheAppsPages(address: String, page: NativeConfigPage) {
        #expect(NativeSettingsPage(address: address) == .config(page))
    }

    @Test(arguments: [
        "/config/automation/edit", "/config/automation/trace", "/config/scene/show/scene.movie",
        "/config/blueprint/edit", "/config/blueprint/other", "/hacs",
    ])
    func anyOtherAddressIsNoPage(address: String) {
        #expect(NativeSettingsPage(address: address) == nil)
    }

    @Test(arguments: [
        AutomationsRoute.automationEditor(id: "1700000000001"), .automationEditor(id: nil),
        .automationEditor(id: nil, isExpanded: true), .automationShow(entityId: "automation.morning"),
        .automationTrace(id: "1700000000001", runId: "r1"), .scriptEditor(id: "good_night"), .scriptEditor(id: nil),
        .scriptShow(entityId: "script.good_night"), .scriptTrace(id: "good_night"),
        .sceneEditor(id: "1700000000002"), .sceneEditor(id: nil), .blueprints, .blueprintImport(url: nil),
        .blueprintImport(url: "https://example.com/motion.yaml?raw=1"),
        .blueprintEditor(path: "homeassistant/motion_light.yaml"),
    ])
    func anEditorsPageComesBackFromItsRouteAndItsAddress(route: AutomationsRoute) {
        let page = NativeSettingsPage.automations(route)
        #expect(NativeSettingsPage(route: page.route) == page)
        #expect(NativeSettingsPage(address: page.address) == page)
        #expect(page.route == NativeSettingsPage.automationsRoutePrefix + route.address)
        #expect(page.address == route.address)
        #expect(page.hashValue == NativeSettingsPage.automations(route).hashValue)
    }

    /// An editor asks before what was changed is lost: at the root of a sheet it draws its own close
    /// button. A blueprint's page has nothing to lose.
    @Test func onlyWhatIsNoEditorIsGivenTheSheetsWayOut() {
        #expect(NativeSettingsPage.automations(.blueprints).needsTheSheetsWayOut)
        #expect(NativeSettingsPage.automations(.blueprintEditor(path: "a/b.yaml")).needsTheSheetsWayOut)
        #expect(NativeSettingsPage.automations(.automationTrace(id: "1", runId: nil)).needsTheSheetsWayOut)
        for address in ["/config/automation/edit/1", "/config/script/edit/a", "/config/scene/edit/1"] {
            #expect(NativeSettingsPage(address: address)?.needsTheSheetsWayOut == false, "\(address)")
        }
    }

    @Test func aRouteIsToldApartFromTheOtherKinds() {
        #expect(NativeSettingsPage.automations(.blueprints).route == "automations:/config/blueprint/dashboard")
        #expect(NativeSettingsPage.automationsRoutePrefix == "automations:")
        // A route names a page of its own kind only.
        #expect(NativeSettingsPage(route: "automations:/config/labels") == nil)
        #expect(NativeSettingsPage(route: "automations:/config/automation/dashboard") == nil)
        #expect(NativeSettingsPage(route: "registries:/config/blueprint/dashboard") == nil)
        #expect(NativeSettingsPage(route: "config:/config/blueprint/dashboard") == nil)
        #expect(NativeSettingsPage(route: "automations:") == nil)
        #expect(NativeSettingsPage(route: "/config/blueprint/dashboard") == nil)
        // Two pages are the same when their routes are.
        let pages: Set<NativeSettingsPage> = [
            .automations(.blueprints), .automations(.blueprints), .automations(.sceneEditor(id: nil)),
            .registries(.labels), .config(.updates),
        ]
        #expect(pages.count == 4)
    }

    // MARK: - The router

    private func router(isAdmin: Bool = true) -> (NativeHomeRouter, NativeHomeRouterDataSourceStub) {
        let router = NativeHomeRouter(context: DashboardContext())
        let dataSource = NativeHomeRouterDataSourceStub()
        dataSource.isAdmin = isAdmin
        router.dataSource = dataSource
        router.didMove(to: "/home")
        return (router, dataSource)
    }

    /// Polls `condition` while the main actor keeps turning, for ten seconds at most.
    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        for _ in 0 ..< 1000 where !condition() {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    @Test func aTapPushesAnEditorWithItsIdAndItsQuery() {
        let (router, dataSource) = router()

        router.openPage("/config/automation/edit/1700000000001")
        router.openPage("/config/script/trace/good_night?run_id=r2")
        router.openPage("/config/blueprint/edit/homeassistant/motion_light.yaml")

        #expect(router.path == [
            "automations:/config/automation/edit/1700000000001",
            "automations:/config/script/trace/good_night?run_id=r2",
            "automations:/config/blueprint/edit/homeassistant/motion_light.yaml",
        ])
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    /// "Edit" in the details of an automation, a script or a scene navigates to its editor's
    /// address, and "Add to" to a new automation's or script's with what it starts with.
    @Test func anEntitysDetailsLeadToItsEditorAndToANewOneStartedWithIt() throws {
        let (router, dataSource) = router()
        let added = DashboardAddToElement.allCases.map { $0.path(forEntityId: "light.ceiling") }

        router.navigate(to: "/config/scene/edit/1700000000002")
        for path in added {
            router.navigate(to: path)
        }

        #expect(router.unsupportedAction == nil)
        #expect(router.path.count == 1 + added.count)
        #expect(router.path.first == "automations:/config/scene/edit/1700000000002")
        for route in router.path.dropFirst() {
            let page = try #require(NativeSettingsPage(route: route))
            switch page {
            case let .automations(.automationEditor(id, _, add)), let .automations(.scriptEditor(id, _, add)):
                #expect(id == nil)
                #expect(add != nil, "\(route)")
            default:
                Issue.record("\(route) is not a new automation's or script's editor")
            }
        }
        withExtendedLifetime(dataSource) {}
    }

    @Test func aLinkPushesTheBlueprintsImportWithItsAddress() async {
        let (router, dataSource) = router()
        let address = "/config/blueprint/dashboard/import?blueprint_url=https%3A%2F%2Fexample.com%2Fmotion.yaml"

        router.open(address: address)
        let isPushed = await waitUntil { !router.path.isEmpty }

        #expect(isPushed)
        #expect(router.path.count == 1)
        #expect(
            router.path.first.flatMap(NativeSettingsPage.init(route:))
                == .automations(.blueprintImport(url: "https://example.com/motion.yaml"))
        )
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    @Test func anEditorIsNotForSomeoneWhoIsNotAnAdministrator() async {
        let (router, dataSource) = router(isAdmin: false)

        router.openPage("/config/automation/edit/1700000000001")
        #expect(router.path.isEmpty)
        #expect(
            router.unsupportedAction?.message
                == L10n.NativeHome.Unsupported.page("/config/automation/edit/1700000000001")
        )

        router.unsupportedAction = nil
        router.open(address: "/config/blueprint/dashboard")
        let isRefused = await waitUntil { router.unsupportedAction != nil }
        #expect(isRefused)
        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/config/blueprint/dashboard"))
        withExtendedLifetime(dataSource) {}
    }

    @Test func anEditorIsNeitherAViewOfTheHomeNorTakenAwayWhenTheHomeChanges() {
        let (router, dataSource) = router()
        router.openPage("/config/scene/edit/new")

        #expect(router.currentViewPath == NativeHomePath.overview)
        router.dashboardDidChange()
        #expect(router.path == ["automations:/config/scene/edit/new"])
        withExtendedLifetime(dataSource) {}
    }

    // MARK: - The search

    @Test func theSearchFindsTheBlueprintsForAnAdministrator() throws {
        let admin = NativeHomeSearchSettings.items(hass: HomeAssistantSnapshot(user: DashboardUser(
            id: "u",
            isAdmin: true
        )))
        let blueprints = try #require(admin.first { $0.title == L10n.NativeHome.Automations.Blueprints.title })
        #expect(blueprints.kind == .setting)
        #expect(blueprints.target == .page("/config/blueprint/dashboard"))
        #expect(blueprints.secondary == L10n.Settings.NavigationBar.title)
        #expect(blueprints.icon?.name == NativeHomeSearchSettings.blueprintsIcon.name)
        // The page it leads to is one the app draws.
        #expect(NativeSettingsPage(address: "/config/blueprint/dashboard") == .automations(.blueprints))

        let anyone = NativeHomeSearchSettings.items(hass: HomeAssistantSnapshot(user: DashboardUser(
            id: "u",
            isAdmin: false
        )))
        #expect(!anyone.contains { $0.title == L10n.NativeHome.Automations.Blueprints.title })
        let nobody = NativeHomeSearchSettings.items(hass: HomeAssistantSnapshot())
        #expect(!nobody.contains { $0.title == L10n.NativeHome.Automations.Blueprints.title })
    }
}
