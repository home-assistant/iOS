import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The native home carries the automation, script and scene editors', the traces' and the
/// blueprints' requests to its server for an administrator, and sends nothing of theirs for
/// anybody else.
///
/// `.isolatedEnvironment`: each test installs a stub server of its own in its own `Current`.
@Suite(.isolatedEnvironment)
@MainActor
struct NativeHomeViewModelDashboardAutomationsHostTests {
    private func viewModel(isAdmin: Bool) async -> (NativeHomeViewModel, NativeHomeStubServer) {
        let home = NativeHomeStubServer.homeReply(isAdmin: isAdmin)
        let stub = NativeHomeStubServer.install { request in
            switch request.type.command {
            case "blueprint/list": HAData(value: ["example/motion.yaml": ["metadata": ["name": "Motion"]]])
            case "call_service": HAData(value: ["context": ["id": "c1"]])
            default: home(request)
            }
        }
        return await (stub.loadedViewModel(), stub)
    }

    @Test func anAdministratorsRequestGoesToTheServer() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: true)

        let reply = try await viewModel.automations(.blueprints(domain: .automation)).get()

        #expect(reply == ["example/motion.yaml": ["metadata": ["name": "Motion"]]])
        #expect(stub.connection.sentCommands.contains("blueprint/list"))
    }

    @Test(arguments: [
        AutomationsServerRequest.blueprints(domain: .automation),
        .runAutomation(entityId: "automation.morning"),
        .delete(kind: .automation, id: "1700000000001"),
        .config(kind: .script, id: "good_night"),
    ])
    func nothingIsSentForAnybodyElse(request: AutomationsServerRequest) async {
        let (viewModel, stub) = await viewModel(isAdmin: false)
        let sentBefore = stub.connection.sentCommands.count

        let result = await viewModel.automations(request)

        #expect(result == .failure(DashboardPanelError(message: nil)))
        #expect(stub.connection.sentCommands.count == sentBefore)
    }

    @Test(arguments: [true, false]) func onlyAnAdministratorIsOfferedTheWebEditor(isAdmin: Bool) async {
        let (viewModel, _) = await viewModel(isAdmin: isAdmin)

        #expect(viewModel.offersWebAutomationEditor == isAdmin)
    }

    @Test func nobodyElseFollowsAnything() async {
        let (viewModel, stub) = await viewModel(isAdmin: false)

        var messages: [HADashboardValue] = []
        for await message in viewModel.automationsUpdates(.triggerPlatforms) {
            messages.append(message)
        }

        #expect(messages.isEmpty)
        #expect(!stub.connection.subscriptions.contains { $0.type.command == "trigger_platforms/subscribe" })
    }

    @Test func anAdministratorFollowsWhatTheServerOffers() async {
        let (viewModel, stub) = await viewModel(isAdmin: true)

        // Read for as long as it takes the subscription to reach the server, then let go of.
        let reading = Task {
            for await _ in viewModel.automationsUpdates(.triggerPlatforms) {}
        }
        var isFollowed = false
        for _ in 0 ..< 200 where !isFollowed {
            try? await Task.sleep(for: .milliseconds(5))
            isFollowed = stub.connection.subscriptions.contains { $0.type.command == "trigger_platforms/subscribe" }
        }
        reading.cancel()

        #expect(isFollowed)
    }
}
