import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The native home carries the dashboards' pages' requests to its server: an administrator's, and
/// for anybody else only what every user may ask. After a change it reads its own copies again.
///
/// `.isolatedEnvironment`: each test installs a stub server of its own in its own `Current`.
@Suite(.isolatedEnvironment)
@MainActor
struct NativeHomeViewModelDashboardDashboardsHostTests {
    private func viewModel(isAdmin: Bool) async -> (NativeHomeViewModel, NativeHomeStubServer) {
        let home = NativeHomeStubServer.homeReply(isAdmin: isAdmin)
        let stub = NativeHomeStubServer.install(reply: { request in
            switch request.type.command {
            case "lovelace/dashboards/list": HAData(value: [[String: Any]]())
            case "lovelace/dashboards/delete", "frontend/set_user_data", "energy/save_prefs", "lovelace/config/save":
                HAData(value: [:])
            case "frontend/get_user_data": HAData(value: ["value": NSNull()])
            default: home(request)
            }
        })
        return await (stub.loadedViewModel(), stub)
    }

    @Test func anAdministratorsRequestGoesToTheServer() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: true)

        let reply = try await viewModel.dashboards(.dashboards).get()

        #expect(reply == [])
        #expect(stub.connection.sentCommands.contains("lovelace/dashboards/list"))
    }

    @Test func whatOnlyAnAdministratorMayAskIsNotSentForAnybodyElse() async {
        let (viewModel, stub) = await viewModel(isAdmin: false)

        let delete = await viewModel.dashboards(.deleteDashboard(id: "abc"))
        let save = await viewModel.dashboards(.saveEnergyPreferences(["energy_sources": []]))
        let config = await viewModel.dashboards(.saveDashboardConfig(urlPath: "a-b", config: ["views": []]))

        #expect(delete == .failure(DashboardPanelError(message: nil)))
        #expect(save == .failure(DashboardPanelError(message: nil)))
        #expect(config == .failure(DashboardPanelError(message: nil)))
        #expect(!stub.connection.sentCommands.contains("lovelace/dashboards/delete"))
        #expect(!stub.connection.sentCommands.contains("energy/save_prefs"))
        #expect(!stub.connection.sentCommands.contains("lovelace/config/save"))
    }

    /// The profile's sheets are every user's: the sidebar is theirs to order.
    @Test func everyUserReadsAndSavesTheirSidebar() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: false)

        _ = try await viewModel.dashboards(.userData(.sidebar)).get()
        _ = try await viewModel.dashboards(.saveUserData(.sidebar, ["panelOrder": ["home"]])).get()

        #expect(stub.connection.sentCommands.contains("frontend/get_user_data"))
        #expect(stub.connection.sentCommands.contains("frontend/set_user_data"))
    }

    @Test func aChangeTheAppDrawsFromIsReadAgain() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: true)
        var sidebarChanges = 0
        viewModel.onSidebarChanged = { sidebarChanges += 1 }
        let panelsBefore = stub.sent("get_panels").count

        _ = try await viewModel.dashboards(.deleteDashboard(id: "abc")).get()

        #expect(sidebarChanges == 1)
        #expect(stub.sent("get_panels").count > panelsBefore)

        // A read changes nothing the app holds.
        let panelsAfter = stub.sent("get_panels").count
        _ = try await viewModel.dashboards(.dashboards).get()
        #expect(sidebarChanges == 1)
        #expect(stub.sent("get_panels").count == panelsAfter)
    }

    @Test func theEnergySourcesAreReadAgainOnceSaved() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: true)
        let before = stub.sent("energy/get_prefs").count

        _ = try await viewModel.dashboards(.saveEnergyPreferences(["energy_sources": []])).get()

        #expect(stub.sent("energy/get_prefs").count > before)
    }

    @Test func aDashboardWhoseConfigurationWasStoredIsReadAgain() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: true)
        let before = stub.sent("lovelace/config").count

        _ = try await viewModel.dashboards(.saveDashboardConfig(urlPath: "rooms", config: ["views": []])).get()
        #expect(stub.sent("lovelace/config").count > before)

        // The overview has no address of its own.
        let beforeOverview = stub.sent("lovelace/config").count
        _ = try await viewModel.dashboards(.saveDashboardConfig(urlPath: nil, config: ["views": []])).get()
        #expect(stub.sent("lovelace/config").count == beforeOverview + 1)
        #expect(stub.sent("lovelace/config").last?.data["url_path"] is NSNull?)
    }

    @Test func eachChangeSaysWhatIsStale() {
        let draft = DashboardDraft(title: "Garden", urlPath: "dashboard-garden")
        let refreshes = NativeHomeViewModel.refreshes(after:)
        #expect(refreshes(.createDashboard(draft)) == .panels)
        #expect(refreshes(.updateDashboard(id: "a", draft)) == .panels)
        #expect(refreshes(.deleteDashboard(id: "a")) == .panels)
        #expect(refreshes(.updatePanel(urlPath: "energy", .reset)) == .panels)
        #expect(refreshes(.saveSystemData(.core, [:])) == .panels)
        #expect(refreshes(.saveUserData(.core, [:])) == .panels)
        #expect(refreshes(.saveUserData(.sidebar, [:])) == .panels)
        #expect(refreshes(.saveEnergyPreferences([:])) == .energy)
        #expect(refreshes(.saveDashboardConfig(urlPath: "a-b", config: [:])) == .dashboard(urlPath: "a-b"))
        #expect(refreshes(.saveDashboardConfig(urlPath: nil, config: [:])) == .dashboard(urlPath: nil))
        #expect(refreshes(.deleteDashboardConfig(urlPath: "a-b")) == .dashboard(urlPath: "a-b"))
        // What the app holds no copy of, and every read.
        #expect(refreshes(.saveSystemData(.energy, [:])) == nil)
        #expect(refreshes(.saveUserData(.energy, [:])) == nil)
        #expect(refreshes(.createResource(type: .module, url: "/a.js")) == nil)
        #expect(refreshes(.startMFASetup(moduleId: "totp")) == nil)
        for request in DashboardsServerRequest.samples where !request.changesServer {
            #expect(refreshes(request) == nil, "\(request.command)")
        }
    }

    /// The profile page finds the sidebar's editor and the multi-factor set-up on its host.
    @Test func theHostAnswersTheProfilesSheets() async {
        let (viewModel, _) = await viewModel(isAdmin: false)
        let host: any DashboardPanelsHost = viewModel
        #expect(host is any DashboardDashboardsHost)
    }
}
