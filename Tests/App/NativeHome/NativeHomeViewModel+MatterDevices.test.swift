import Foundation
import HADashboardPanelsKit
@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import Testing

/// How the native home adds a Matter device: the system is given the server's Thread network, and its
/// set-up is shown.
///
/// `.sharedState`: the Thread network is handed over in the settings the Matter extension reads.
@Suite(.sharedState)
@MainActor
struct NativeHomeViewModelMatterDevicesTests {
    private final class ThreadClient: ThreadClientProtocol {
        var saved: [String] = []
        var failure: Error?

        func retrieveAllCredentials() async throws -> [ThreadCredential] { [] }
        func saveCredential(macExtendedAddress: String, operationalDataSet: String) async throws {
            saved.append("\(macExtendedAddress) \(operationalDataSet)")
            if let failure {
                throw failure
            }
        }

        func saveCredential(
            macExtendedAddress: String,
            operationalDataSet: String,
            completion: @escaping (Error?) -> Void
        ) {
            completion(failure)
        }

        func deleteCredential(macExtendedAddress: String, completion: @escaping (Error?) -> Void) {
            completion(nil)
        }
    }

    private struct Refused: LocalizedError {
        var errorDescription: String? { "Refused" }
    }

    private static let network: HADashboardValue = [
        "active_operational_dataset": "0e08", "mac_extended_address": "aabb", "extended_pan_id": "2222",
    ]

    /// Runs with a Matter of the test's own, and puts the app's back, with the network in the keychain:
    /// `.sharedState` puts the settings store back, not what is in it.
    private func withMatter<T>(_ change: (MatterWrapper) -> Void, _ body: () async throws -> T) async rethrows -> T {
        let matter = Current.matter
        let store = Current.settingsStore
        let network = (
            store.matterLastPreferredNetWorkMacExtendedAddress,
            store.matterLastPreferredNetWorkActiveOperationalDataset,
            store.matterLastPreferredNetWorkExtendedPANID
        )
        defer {
            Current.matter = matter
            store.matterLastPreferredNetWorkMacExtendedAddress = network.0
            store.matterLastPreferredNetWorkActiveOperationalDataset = network.1
            store.matterLastPreferredNetWorkExtendedPANID = network.2
        }
        let own = MatterWrapper()
        change(own)
        Current.matter = own
        return try await body()
    }

    @Test func theSystemIsGivenTheServersThreadNetwork() async {
        let client = ThreadClient()
        await withMatter({ $0.threadClientService = client }) {
            let viewModel = await NativeHomeStubServer.install().loadedViewModel()
            let refused = await viewModel.handOverThreadNetwork(Self.network)
            #expect(refused == nil)
            #expect(client.saved == ["aabb 0e08"])
            client.failure = Refused()
            let said = await viewModel.handOverThreadNetwork(Self.network)
            #expect(said == "Refused")
        }
    }

    @Test func aServerWithoutAWholeNetworkGivesNone() async {
        let client = ThreadClient()
        await withMatter({ $0.threadClientService = client }) {
            let viewModel = await NativeHomeStubServer.install().loadedViewModel()
            for network in [nil, ["active_operational_dataset": "0e08"]] as [HADashboardValue?] {
                let refused = await viewModel.handOverThreadNetwork(network)
                #expect(refused == nil)
            }
            #expect(client.saved.isEmpty)
            // What an earlier device was given is not left for this one.
            #expect(Current.settingsStore.matterLastPreferredNetWorkExtendedPANID == nil)
        }
    }

    @Test func theSystemsSetUpIsShownForTheServerAndSaysTheName() async {
        var asked: [Identifier<Server>] = []
        await withMatter({ matter in
            matter.commission = { server in
                asked.append(server.identifier)
                return .value("Hall sensor")
            }
        }) {
            let stub = NativeHomeStubServer.install()
            let viewModel = await stub.loadedViewModel()
            #expect(viewModel.canAddMatterDevices == Current.matter.isAvailable)
            let added = await viewModel.addMatterDevice()
            #expect(added == .success("Hall sensor"))
            #expect(asked == [stub.server.identifier])
            Current.matter.commission = { _ in Promise(error: Refused()) }
            let left = await viewModel.addMatterDevice()
            #expect(left == .failure(DashboardPanelError(message: nil)))
        }
    }
}
