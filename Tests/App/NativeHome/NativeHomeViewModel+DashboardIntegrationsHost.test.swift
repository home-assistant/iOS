import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The native home carries the integrations' panels' requests and subscriptions to its server for
/// an administrator, and sends nothing of theirs for anybody else: neither what only reads nor
/// what cannot be taken back.
///
/// `.isolatedEnvironment`: each test installs a stub server of its own in its own `Current`.
@Suite(.isolatedEnvironment)
@MainActor
struct NativeHomeViewModelDashboardIntegrationsHostTests {
    private func viewModel(isAdmin: Bool) async -> (NativeHomeViewModel, NativeHomeStubServer) {
        let home = NativeHomeStubServer.homeReply(isAdmin: isAdmin)
        let stub = NativeHomeStubServer.install { request in
            switch request.type.command {
            case "zha/groups": HAData(value: [["group_id": 2, "name": "Lamps"]])
            case "zwave_js/hard_reset_controller": HAData(value: NSNull())
            default: home(request)
            }
        }
        return await (stub.loadedViewModel(), stub)
    }

    @Test func anAdministratorsRequestGoesToTheServer() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: true)

        let reply = try await viewModel.integrations(.zha(.groups)).get()

        #expect(reply == [["group_id": 2, "name": "Lamps"]])
        #expect(stub.connection.sentCommands.contains("zha/groups"))
    }

    @Test func anAdministratorMaySendWhatCannotBeTakenBack() async throws {
        let (viewModel, stub) = await viewModel(isAdmin: true)

        let reply = try await viewModel.integrations(.zwaveJS(.hardResetController(entryId: "01jentry"))).get()

        #expect(reply == .null)
        #expect(stub.connection.sentCommands.contains("zwave_js/hard_reset_controller"))
    }

    @Test(arguments: [
        IntegrationsServerRequest.zha(.groups),
        .zha(.removeDevice(ieee: "00:11")),
        .zha(.changeChannel(nil)),
        .zwaveJS(.hardResetController(entryId: "01jentry")),
        .matter(.removeFabric(deviceId: "dev1", fabricIndex: 2)),
        .thread(.deleteDataset(datasetId: "01jdataset")),
        .thread(.otbrSetNetwork(extendedAddress: "aabb", datasetId: "01jdataset")),
        .mqtt(.publish(topic: "a/b", payload: "1", qos: 0, retain: false)),
        .common(.configEntries(domain: "zha")),
        .radioFrequency(.list),
        .modbus(.connections),
        .serial(.ports),
    ])
    func nothingIsSentForAnybodyElse(request: IntegrationsServerRequest) async {
        let (viewModel, stub) = await viewModel(isAdmin: false)
        let sentBefore = stub.connection.sentCommands.count

        let result = await viewModel.integrations(request)

        #expect(result == .failure(DashboardPanelError(message: nil)))
        #expect(stub.connection.sentCommands.count == sentBefore)
    }

    @Test(arguments: [
        IntegrationsServerSubscription.zha(.permitJoin(duration: 254, ieee: nil)),
        .zwaveJS(.addNode(entryId: "01jentry")), .zwaveJS(.removeNode(entryId: "01jentry")),
        .zwaveJS(.removeFailedNode(deviceId: "dev1")), .thread(.discoverRouters), .bluetooth(.advertisements),
        .mqtt(.topic("#", qos: nil)),
    ])
    func nobodyElseFollowsOrStartsAnything(subscription: IntegrationsServerSubscription) async {
        let (viewModel, stub) = await viewModel(isAdmin: false)

        var messages: [HADashboardValue] = []
        for await message in viewModel.integrationsEvents(subscription) {
            messages.append(message)
        }

        #expect(messages.isEmpty)
        #expect(!stub.connection.subscriptions.contains { $0.type.command == subscription.name })
    }

    @Test func anAdministratorOpensASubscription() async {
        let (viewModel, stub) = await viewModel(isAdmin: true)

        // Read for as long as it takes the subscription to reach the server, then let go of.
        let reading = Task {
            for await _ in viewModel.integrationsEvents(.zha(.permitJoin(duration: 254, ieee: nil))) {}
        }
        var isOpen = false
        for _ in 0 ..< 200 where !isOpen {
            try? await Task.sleep(for: .milliseconds(5))
            isOpen = stub.connection.subscriptions.contains { $0.type.command == "zha/devices/permit" }
        }
        reading.cancel()

        #expect(isOpen)
        let sent = stub.connection.subscriptions.first { $0.type.command == "zha/devices/permit" }
        #expect(sent?.shouldRetry == false)
        #expect(sent?.data["duration"] as? Int == 254)
    }
}
