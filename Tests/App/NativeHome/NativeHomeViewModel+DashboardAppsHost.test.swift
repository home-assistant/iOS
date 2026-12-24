import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The native home carries the Apps pages' requests and the Supervisor's events to its server for
/// an administrator of a server that has the Supervisor, and sends nothing of theirs for anybody
/// else or to any other server: neither what only reads nor what cannot be taken back.
///
/// `.isolatedEnvironment`: each test installs a stub server of its own in its own `Current`.
@Suite(.isolatedEnvironment)
@MainActor
struct NativeHomeViewModelDashboardAppsHostTests {
    private func viewModel(isAdmin: Bool, hasSupervisor: Bool) async -> (NativeHomeViewModel, NativeHomeStubServer) {
        let home = NativeHomeStubServer.homeReply(
            isAdmin: isAdmin,
            components: hasSupervisor ? ["conversation", "hassio"] : ["conversation"]
        )
        let stub = NativeHomeStubServer.install { request in
            switch request.type.command {
            case "supervisor/api": HAData(value: ["addons": [["slug": "core_ssh", "name": "Terminal"]]])
            default: home(request)
            }
        }
        return await (stub.loadedViewModel(), stub)
    }

    private static let requests: [AppsServerRequest] = [
        .apps, .jobs, .app(slug: "core_ssh"), .stats(slug: "core_ssh"), .changelog(slug: "core_ssh"),
        .start(slug: "core_ssh"), .stop(slug: "core_ssh"), .restart(slug: "core_ssh"), .rebuild(slug: "core_ssh"),
        .uninstall(slug: "core_ssh", removesConfiguration: true), .setOption(slug: "core_ssh", .watchdog(false)),
        .setProtected(slug: "core_ssh", false), .reloadStore, .validateOptions(slug: "core_ssh"),
        .store, .install(slug: "core_ssh"),
        .documentation(slug: "core_ssh"), .audioHardware, .setOptions(slug: "core_ssh", options: nil),
        .setOptions(slug: "core_ssh", options: ["port": 22]), .setNetwork(slug: "core_ssh", ports: nil),
        .setAudio(slug: "core_ssh", input: nil, output: nil),
        .repositories, .addRepository(url: "https://example.com/apps"), .removeRepository(slug: "a0d7b954"),
        .registries, .addRegistry(ContainerRegistryLogin(host: "ghcr.io", username: "ada", password: "s3cret")),
        .removeRegistry(host: "ghcr.io"),
    ]

    @Test func anAdministratorsRequestGoesToTheSupervisor() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: true, hasSupervisor: true)
        #expect(viewModel.hasApps)

        let reply = try await viewModel.apps(.apps).get()

        #expect(SupervisorApp.list(from: reply).map(\.slug) == ["core_ssh"])
        let sent = try #require(stub.sent("supervisor/api").last)
        #expect(NSDictionary(dictionary: sent.data) == ["endpoint": "/addons", "method": "get"])
    }

    @Test func anAdministratorMaySendWhatCannotBeTakenBack() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: true, hasSupervisor: true)

        _ = try await viewModel.apps(.uninstall(slug: "core_ssh", removesConfiguration: true)).get()

        let sent = try #require(stub.sent("supervisor/api").last)
        #expect(sent.data["endpoint"] as? String == "/addons/core_ssh/uninstall")
        #expect((sent.data["data"] as? [String: Any])?["remove_config"] as? Bool == true)
        #expect(!sent.shouldRetry)
    }

    @Test(arguments: [(false, true), (true, false), (false, false)])
    func nothingIsSentForAnybodyElseOrWithoutTheSupervisor(isAdmin: Bool, hasSupervisor: Bool) async {
        let (viewModel, stub) = await viewModel(isAdmin: isAdmin, hasSupervisor: hasSupervisor)
        #expect(!viewModel.hasApps)

        for request in Self.requests {
            let result = await viewModel.apps(request)
            #expect(result == .failure(DashboardPanelError(message: nil)), "\(request)")
        }
        var messages: [HADashboardValue] = []
        for await message in viewModel.appsEvents(.supervisorEvents) {
            messages.append(message)
        }

        #expect(messages.isEmpty)
        #expect(stub.sent("supervisor/api").isEmpty)
        #expect(!stub.connection.subscriptions.contains { $0.type.command == "supervisor/subscribe" })
    }

    @Test func anAdministratorFollowsTheSupervisorsEvents() async {
        let (viewModel, stub) = await viewModel(isAdmin: true, hasSupervisor: true)

        // Read for as long as it takes the subscription to reach the server, then let go of.
        let reading = Task {
            for await _ in viewModel.appsEvents(.supervisorEvents) {}
        }
        var isOpen = false
        for _ in 0 ..< 200 where !isOpen {
            try? await Task.sleep(for: .milliseconds(5))
            isOpen = stub.connection.subscriptions.contains { $0.type.command == "supervisor/subscribe" }
        }
        reading.cancel()

        #expect(isOpen)
    }
}
