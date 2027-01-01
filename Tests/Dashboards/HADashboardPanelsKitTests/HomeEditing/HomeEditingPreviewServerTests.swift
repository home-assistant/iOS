import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

// swiftformat:disable hoistAwait hoistTry

/// The preview host's answers to the editors around the home dashboard.
@MainActor
struct HomeEditingPreviewServerTests {
    @Test func itAnswersWhatIsKeptAndKeepsWhatIsSaved() async throws {
        let host = DashboardPanelsPreviewHost()
        let home = try await host.homeEditing(.systemData(.home)).get()
        #expect(home["value"]?["favorite_entities"]?.arrayValue?.count == 2)
        let security = try await host.homeEditing(.systemData(.security)).get()
        #expect(security["value"]?["alert_entities"]?.arrayValue?.count == 2)
        let core = try await host.homeEditing(.systemData(.core)).get()
        #expect(core == ["value": .null])
        let panels = try await host.homeEditing(.panels).get()
        #expect(panels["map"]?["title"] == "map")
        let dashboard = try await host.homeEditing(.dashboardConfiguration(urlPath: "map")).get()
        #expect(dashboard["views"]?.arrayValue?.count == 2)
        #expect(await (try? host.homeEditing(.dashboardConfiguration(urlPath: "none")).get()) == nil)
        let apps = try await host.homeEditing(.appPanels).get()
        #expect(apps["panels"]?["core_ssh"]?["title"] == "Terminal")

        let save = HomeEditingServerRequest.saveSystemData(.home, ["hide_welcome_message": true])
        let saved = try await host.homeEditing(save).get()
        #expect(saved == .null)
        #expect(host.homeEditingServer.saved == [save])
        let after = try await host.homeEditing(.systemData(.home)).get()
        #expect(after == ["value": ["hide_welcome_message": true]])
    }

    @Test func aRefusedSaveKeepsNothing() async {
        let host = DashboardPanelsPreviewHost()
        host.homeEditingServer.acceptsSaves = false
        let result = await host.homeEditing(.saveSystemData(.home, [:]))
        #expect((try? result.get()) == nil)
        #expect(host.homeEditingServer.saved.isEmpty)
    }
}
