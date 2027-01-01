import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

// swiftformat:disable hoistAwait hoistTry

/// The fixture server of the dashboards slice answers as a server would and keeps what is changed,
/// and the words of the slice are the frontend's.
@MainActor
struct DashboardsPreviewServerTests {
    @Test func thePreviewHostAnswersFromItsOwnServerAndRecordsWhatWasAsked() async throws {
        let host = DashboardPanelsPreviewHost()
        let dashboards = try await host.dashboards(.dashboards).get()
        #expect(dashboards.arrayValue?.count == 3)
        #expect(host.dashboardsServer.requests == [.dashboards])
        // The same server every time it is asked for.
        let server = host.dashboardsServer
        #expect(host.dashboardsServer === server)
    }

    @Test func aDashboardIsMadeChangedAndDeleted() throws {
        let server = DashboardsPreviewServer()
        var draft = DashboardDraft(title: "Garden", icon: "mdi:flower", urlPath: "dashboard-garden")
        let created = try server.answer(.createDashboard(draft)).get()
        #expect(created["id"] == "dashboard_garden")
        #expect(server.dashboards.count == 4)
        #expect(throws: DashboardPanelError.self) {
            try server.answer(.createDashboard(draft)).get()
        }
        draft.title = "Back garden"
        let updated = try server.answer(.updateDashboard(id: "dashboard_garden", draft)).get()
        #expect(updated["title"] == "Back garden")
        #expect(updated["url_path"] == "dashboard-garden")
        _ = server.answer(.deleteDashboard(id: "dashboard_garden"))
        #expect(server.dashboards.count == 3)
    }

    @Test func aDashboardWithoutStoredConfigurationSaysSo() throws {
        let server = DashboardsPreviewServer()
        guard case let .failure(error) = server.answer(.dashboardConfig(urlPath: "map", force: false)) else {
            Issue.record("A dashboard with nothing stored answered with a configuration")
            return
        }
        #expect(DashboardTakeControl.isMissingConfig(error.message))
        _ = server.answer(.saveDashboardConfig(urlPath: "map", config: ["views": []]))
        #expect(try server.answer(.dashboardConfig(urlPath: "map", force: false)).get() == ["views": []])
    }

    @Test func aPanelIsChangedAndPutBack() throws {
        let server = DashboardsPreviewServer()
        _ = server.answer(.updatePanel(urlPath: "light", PanelUpdates(title: .some("Lamps"), icon: .some(nil))))
        #expect(server.panels["light"]?["title"] == "Lamps")
        _ = server.answer(.updatePanel(urlPath: "light", .reset))
        #expect(server.panels["light"]?["title"] == "light")
        #expect(server.panels["light"]?["icon"] == "mdi:lamps")
    }

    @Test func whatIsKeptIsHandedBackUnderItsKey() throws {
        let server = DashboardsPreviewServer()
        #expect(try server.answer(.systemData(.core)).get()["value"] == nil)
        _ = server.answer(.saveSystemData(.core, ["default_panel": "map"]))
        #expect(try server.answer(.systemData(.core)).get()["value"] == ["default_panel": "map"])
        _ = server.answer(.saveUserData(.sidebar, ["panelOrder": ["map"]]))
        #expect(try server.answer(.userData(.sidebar)).get()["value"] == ["panelOrder": ["map"]])
    }

    @Test func resourcesAreMadeChangedAndDeleted() throws {
        let server = DashboardsPreviewServer()
        let created = try server.answer(.createResource(type: .module, url: "/local/new.js")).get()
        let id = try #require(created["id"]?.stringValue)
        #expect(server.resources.count == 4)
        _ = server.answer(.updateResource(id: id, type: .css, url: "/local/new.css"))
        #expect(DashboardResource.resources(.array(server.resources)).first { $0.id == id }?.type == .css)
        _ = server.answer(.deleteResource(id: id))
        #expect(server.resources.count == 3)
        #expect(try server.answer(.lovelaceInfo).get() == ["resource_mode": "storage"])
    }

    @Test func aRefusalIsWhatEveryRequestIsAnsweredWith() {
        let server = DashboardsPreviewServer()
        server.refusal = DashboardPanelError(message: "Unauthorized")
        #expect(server.answer(.dashboards) == .failure(DashboardPanelError(message: "Unauthorized")))
    }

    // MARK: - Words

    @Test func aBuiltInDashboardIsNamedByTheFrontendsWordForItsPanel() {
        let strings = DashboardsManagementStrings()
        #expect(strings.title(of: ManagedDashboard(urlPath: "light", title: "light", kind: .builtIn)) == "Lights")
        #expect(strings.title(of: ManagedDashboard(urlPath: "home", title: nil, kind: .builtIn)) == "Overview")
        #expect(strings.title(of: ManagedDashboard(urlPath: "custom", title: "Custom", kind: .builtIn)) == "Custom")
        #expect(strings.title(of: ManagedDashboard(urlPath: "rooms-1", title: "Rooms")) == "Rooms")
        #expect(strings.title(of: ManagedDashboard(urlPath: "rooms-1", title: nil)) == "rooms-1")
        #expect(strings.confirmDeleteTitle("Rooms") == "Delete Rooms?")
        #expect(strings.duplicateTitle("Rooms") == "Rooms (copy)")
        #expect(strings.resourceConfirmDeleteText("/local/a.js") == "/local/a.js will be permanently deleted.")
        #expect(strings.resourceTypeName(.module) == "JavaScript module")
        #expect(strings.resourceTypeName(.unknown) == "unknown")
        #expect(strings.takeControlFailed("No") == "Saving failed: No")
    }

    @Test func aMyLinkThatLeadsNowhereSaysWhatTheFrontendSays() {
        let strings = DashboardsMyLinkStrings()
        #expect(strings.message(for: MyLinkFailure(kind: .urlError)) == "The provided URL is invalid.")
        #expect(strings.message(for: MyLinkFailure(kind: .notSupported)).hasPrefix("This redirect is not supported"))
        #expect(
            strings.message(for: MyLinkFailure(kind: .noComponent, component: "zha")) { _ in "Zigbee" }
                == "This redirect is not supported by your Home Assistant instance. You need the integration Zigbee "
                + "to use this redirect."
        )
        let noSupervisor = MyLinkFailure(kind: .noSupervisor, component: "hassio")
        #expect(strings.message(for: noSupervisor).contains("Home Assistant OS"))
        #expect(strings.message(for: MyLinkFailure(kind: .notApp)).contains("Companion app"))
        #expect(strings.message(for: MyLinkFailure(kind: .unknown)) == "An unknown error occurred")
    }
}
