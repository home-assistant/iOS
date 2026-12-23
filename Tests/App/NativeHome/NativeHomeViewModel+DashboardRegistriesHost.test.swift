import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The native home carries the registries' requests to its server for an administrator, and sends
/// nobody else's that the server only takes from one.
///
/// `.isolatedEnvironment`: each test installs a stub server of its own in its own `Current`.
@Suite(.isolatedEnvironment)
@MainActor
struct NativeHomeViewModelDashboardRegistriesHostTests {
    private func viewModel(isAdmin: Bool) async -> (NativeHomeViewModel, NativeHomeStubServer) {
        let home = NativeHomeStubServer.homeReply(isAdmin: isAdmin)
        let stub = NativeHomeStubServer.install { request in
            switch request.type.command {
            case "config/label_registry/create": HAData(value: ["label_id": "night"])
            case "auth/sign_path": HAData(value: ["path": "/signed"])
            default: home(request)
            }
        }
        return await (stub.loadedViewModel(), stub)
    }

    @Test func anAdministratorsRequestGoesToTheServer() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: true)

        let reply = try await viewModel.registries(.createLabel(values: ["name": "Night"])).get()

        #expect(reply == ["label_id": "night"])
        #expect(stub.connection.sentCommands.contains("config/label_registry/create"))
    }

    @Test func aRequestForAdministratorsIsNotSentForAnybodyElse() async {
        let (viewModel, stub) = await viewModel(isAdmin: false)

        let result = await viewModel.registries(.createLabel(values: ["name": "Night"]))

        #expect(result == .failure(DashboardPanelError(message: nil)))
        #expect(!stub.connection.sentCommands.contains("config/label_registry/create"))
    }

    @Test func whatAnybodyMayAskIsSentForAnybody() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: false)
        let path = RegistriesServerRequest.diagnosticsPath(entryId: "01JENTRY")

        let reply = try await viewModel.registries(.signPath(path: path)).get()

        #expect(reply == ["path": "/signed"])
        #expect(stub.connection.sentCommands.contains("auth/sign_path"))
    }
}
