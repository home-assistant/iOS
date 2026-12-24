import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The native home carries the system's pages' requests and subscriptions to its server for an
/// administrator, and nothing of theirs for anybody else.
///
/// `.isolatedEnvironment`: each test installs a stub server of its own in its own `Current`.
@Suite(.isolatedEnvironment)
@MainActor
struct NativeHomeViewModelDashboardSystemPagesHostTests {
    private func viewModel(isAdmin: Bool) async -> (NativeHomeViewModel, NativeHomeStubServer) {
        let home = NativeHomeStubServer.homeReply(isAdmin: isAdmin)
        let stub = NativeHomeStubServer.install(reply: { request in
            switch request.type.command {
            case "backup/info": HAData(value: ["backups": []])
            case "backup/delete": HAData(value: [:])
            default: home(request)
            }
        }, subscriptions: { request in
            request.type.command == "ssdp/subscribe_discovery"
                ? (.success(.empty), [HAData(value: ["add": [["name": "TV"]]])])
                : (nil, [])
        })
        return await (stub.loadedViewModel(), stub)
    }

    @Test func anAdministratorsRequestGoesToTheServer() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: true)

        let reply = try await viewModel.systemPages(.backupInfo).get()

        #expect(reply == ["backups": []])
        #expect(stub.connection.sentCommands.contains("backup/info"))
    }

    @Test func nothingIsSentForAnybodyElse() async {
        let (viewModel, stub) = await viewModel(isAdmin: false)

        let read = await viewModel.systemPages(.backupInfo)
        let change = await viewModel.systemPages(.deleteBackup(id: "abc123"))

        #expect(read == .failure(SystemPagesServerError()))
        #expect(change == .failure(SystemPagesServerError()))
        #expect(!stub.connection.sentCommands.contains("backup/info"))
        #expect(!stub.connection.sentCommands.contains("backup/delete"))
    }

    @Test func anAdministratorFollowsWhatTheServerSends() async {
        let (viewModel, stub) = await viewModel(isAdmin: true)

        var first: HADashboardValue?
        for await message in viewModel.systemPagesEvents(.ssdpDiscovery) {
            first = message
            break
        }

        #expect(first == ["add": [["name": "TV"]]])
        #expect(stub.connection.subscriptions.map(\.type.command).contains("ssdp/subscribe_discovery"))
    }

    @Test func nothingIsFollowedForAnybodyElse() async {
        let (viewModel, stub) = await viewModel(isAdmin: false)

        var messages: [HADashboardValue] = []
        for await message in viewModel.systemPagesEvents(.ssdpDiscovery) {
            messages.append(message)
        }

        #expect(messages.isEmpty)
        #expect(!stub.connection.subscriptions.map(\.type.command).contains("ssdp/subscribe_discovery"))
    }
}
