import HADashboardUIKit
import SwiftUI

/// The container registries the Supervisor logs in to (`ha-config-apps-registries.ts`), and adding
/// and removing a login. A password goes to the server with the login and is not kept.
@MainActor
final class DashboardAppRegistriesModel<Host: DashboardAppsHost>: ObservableObject {
    @Published private(set) var registries: DashboardSystemLoadState<[ContainerRegistry]> = .loading
    /// What went wrong with a removal.
    @Published var error: String?

    private let host: Host

    init(host: Host) {
        self.host = host
    }

    private static var unknownError: String { "Unknown error, see supervisor logs" }

    func load() async {
        switch await host.apps(.registries) {
        case let .success(value):
            registries = .loaded(ContainerRegistry.list(from: value))
        case let .failure(failure):
            if registries.value == nil {
                registries = .failed(failure.message ?? Self.unknownError)
            }
        }
    }

    /// What the server said went wrong, `nil` once the login is added.
    func add(_ login: ContainerRegistryLogin) async -> String? {
        guard login.isComplete else {
            return Self.unknownError
        }
        if case let .failure(failure) = await host.apps(.addRegistry(login)) {
            return failure.message ?? Self.unknownError
        }
        await load()
        return nil
    }

    func remove(_ registry: ContainerRegistry) async {
        if case let .failure(failure) = await host.apps(.removeRegistry(host: registry.host)) {
            error = failure.message ?? Self.unknownError
            return
        }
        await load()
    }
}
