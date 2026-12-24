import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The native home carries the requests of the editors around the home dashboard to its server:
/// an administrator's saves, and for anybody else only what every user may read. Its menu opens
/// the home's editor.
///
/// `.isolatedEnvironment`: each test installs a stub server of its own in its own `Current`.
@Suite(.isolatedEnvironment)
@MainActor
struct NativeHomeViewModelDashboardHomeEditingHostTests {
    private func viewModel(isAdmin: Bool) async -> (NativeHomeViewModel, NativeHomeStubServer) {
        let home = NativeHomeStubServer.homeReply(isAdmin: isAdmin)
        let stub = NativeHomeStubServer.install(reply: { request in
            switch request.type.command {
            case "frontend/set_system_data": HAData(value: [:])
            case "config/area_registry/list": HAData(value: [["area_id": "kitchen", "name": "Kitchen"]])
            default: home(request)
            }
        })
        return await (stub.loadedViewModel(), stub)
    }

    @Test func anAdministratorsSaveGoesToTheServer() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: true)

        _ = try await viewModel.homeEditing(.saveSystemData(.home, ["hide_welcome_message": true])).get()

        let sent = try #require(stub.sent("frontend/set_system_data").last)
        #expect(sent.data["key"] as? String == "home")
        #expect((sent.data["value"] as? [String: Any])?["hide_welcome_message"] as? Bool == true)
        viewModel.stop()
    }

    @Test func aSaveIsNotSentForAnybodyElseButTheyRead() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: false)
        let readsBefore = stub.sent("get_panels").count

        let save = await viewModel.homeEditing(.saveSystemData(.home, [:]))
        _ = try await viewModel.homeEditing(.panels).get()

        #expect(save == .failure(DashboardPanelError(message: nil)))
        #expect(stub.sent("frontend/set_system_data").isEmpty)
        #expect(stub.sent("get_panels").count == readsBefore + 1)
        viewModel.stop()
    }

    @Test func theMenuOpensTheHomesEditorForTheOverviewAndTheAreasForAnArea() async throws {
        let (viewModel, _) = await viewModel(isAdmin: true)
        #expect(!viewModel.router.isEditingHome)

        // An area the server does not have (any more) has nothing to edit.
        viewModel.edit(viewPath: "areas-nowhere")
        #expect(viewModel.router.editedArea == nil)

        viewModel.edit(viewPath: "areas-kitchen")
        #expect(!viewModel.router.isEditingHome)
        #expect(viewModel.router.unsupportedAction == nil)
        #expect(viewModel.router.editedArea?.id == "kitchen")

        viewModel.router.editedArea = nil
        viewModel.edit(viewPath: NativeHomePath.overview)
        #expect(viewModel.router.isEditingHome)
        #expect(viewModel.router.editedArea == nil)

        viewModel.router.isEditingHome = false
        let first = try #require(viewModel.dashboard?.views.first?.id)
        viewModel.edit(viewPath: first)
        #expect(viewModel.router.isEditingHome)
        viewModel.stop()
    }

    @Test func theSecurityPagesMenuOpensItsEditorForAnAdministrator() async {
        let (viewModel, _) = await viewModel(isAdmin: true)
        #expect(viewModel.editTitle(forViewPath: "security") == L10n.NativeHome.HomeEditing.Security.title)
        #expect(viewModel.editTitle(forViewPath: "climate") == nil)

        viewModel.edit(viewPath: "security")
        #expect(viewModel.router.isEditingSecurity)
        #expect(!viewModel.router.isEditingHome)
        viewModel.stop()

        let (other, _) = await self.viewModel(isAdmin: false)
        #expect(other.editTitle(forViewPath: "security") == nil)
        other.stop()
    }
}
