@testable import HomeAssistant
import ObjectMapper
import PromiseKit
@testable import Shared
import SharedTesting
import Testing

/// What the servers list does once the authentication of a selected server settles: success moves
/// the flow on to the permissions steps, a cancelled flow quietly resets, and a failure is shown.
///
/// `.sharedState`: the tests swap `Current.bonjour`, `Current.servers`, `Current.sensors` and the
/// settings store, which the view model reads from main-queue callbacks.
@Suite(.sharedState)
@MainActor
struct OnboardingServersListViewModelAuthenticationTests {
    private enum Failure: Error {
        case refused
    }

    private struct World {
        let viewModel: OnboardingServersListViewModel
        let bonjour: MockBonjour
        let servers: FakeServerManager
        let presenter: OnboardingAuthPresenter
    }

    private func withWorld(serverCount: Int, _ body: (World) async throws -> Void) async throws {
        let previousBonjour = Current.bonjour
        let previousServers = Current.servers
        let previousSensors = Current.sensors
        let settings = PrivateSettingsStore()
        defer {
            Current.bonjour = previousBonjour
            Current.servers = previousServers
            Current.sensors = previousSensors
            settings.restore()
        }

        let bonjour = MockBonjour()
        Current.bonjour = { bonjour }
        let servers = FakeServerManager()
        for _ in 0 ..< serverCount {
            servers.all.append(IdleWebViewController.loopbackServer())
        }
        Current.servers = servers
        Current.sensors = SensorContainer()

        let viewModel = OnboardingServersListViewModel(shouldDismissOnSuccess: false)
        try await body(World(
            viewModel: viewModel,
            bonjour: bonjour,
            servers: servers,
            presenter: OnboardingAuthPresenter()
        ))
    }

    private func instance() throws -> DiscoveredHomeAssistant {
        try DiscoveredHomeAssistant(
            JSON: ["uuid": "instance-id", "internal_url": "http://127.0.0.1:9", "location_name": "Lab"],
            context: nil
        )
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while !condition() {
            if Date() > deadline { return false }
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
        return true
    }

    private func pushedPermissionsServer(_ presenter: OnboardingAuthPresenter) -> Server? {
        for destination in presenter.path {
            if case let .permissions(server) = destination {
                return server
            }
        }
        return nil
    }

    @Test(arguments: [1, 2])
    func successMovesOnToThePermissions(serverCount: Int) async throws {
        try await withWorld(serverCount: serverCount) { world in
            let server = try #require(world.servers.all.first)
            let auth = SettledOnboardingAuth(outcome: .value(server))
            world.viewModel.makeAuthentication = { auth }
            world.viewModel.manualInputLoading = true

            try world.viewModel.selectInstance(instance(), presenter: world.presenter)

            await #expect(waitUntil { world.viewModel.onboardingServer != nil })
            #expect(world.viewModel.onboardingServer?.identifier == server.identifier)
            #expect(auth.authenticatedInstances.map(\.uuid) == ["instance-id"])
            await #expect(waitUntil { pushedPermissionsServer(world.presenter)?.identifier == server.identifier })
            #expect(world.bonjour.stopCalled)
            #expect(!world.viewModel.manualInputLoading)
            #expect(!world.viewModel.showError)
        }
    }

    @Test func aCancelledFlowResetsQuietly() async throws {
        try await withWorld(serverCount: 1) { world in
            world.viewModel.makeAuthentication = { SettledOnboardingAuth(outcome: Promise(error: PMKError.cancelled)) }
            world.viewModel.invitationLoading = true

            try world.viewModel.selectInstance(instance(), presenter: world.presenter)
            #expect(world.viewModel.currentlyInstanceLoading != nil)

            await #expect(waitUntil { world.viewModel.currentlyInstanceLoading == nil })
            #expect(!world.viewModel.invitationLoading)
            #expect(!world.viewModel.showError)
            #expect(world.viewModel.error == nil)
        }
    }

    @Test func aFailureIsShown() async throws {
        try await withWorld(serverCount: 1) { world in
            world.viewModel.makeAuthentication = { SettledOnboardingAuth(outcome: Promise(error: Failure.refused)) }

            try world.viewModel.selectInstance(instance(), presenter: world.presenter)

            await #expect(waitUntil { world.viewModel.showError })
            #expect(world.viewModel.error is Failure)
        }
    }
}
