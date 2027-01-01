import HADashboardUIKit
import SwiftUI

/// The repositories the store reads, as they are managed (`ha-config-apps-repositories.ts`): the
/// added ones, which of them installed apps come from, and adding and removing one.
@MainActor
final class DashboardAppRepositoriesModel<Host: DashboardAppsHost>: ObservableObject {
    @Published private(set) var repositories: DashboardSystemLoadState<[AppRepository]> = .loading
    @Published private(set) var installed: [SupervisorApp] = []
    /// What went wrong with a removal.
    @Published var error: String?

    private let host: Host

    init(host: Host) {
        self.host = host
    }

    private static var unknownError: String { "Unknown error, see supervisor logs" }

    /// Both lists: a repository is offered for removal only once it is known what uses it.
    func load(locale: Locale) async {
        async let repositories = host.apps(.repositories)
        async let apps = host.apps(.apps)
        switch await (repositories, apps) {
        case let (.success(repositories), .success(apps)):
            installed = SupervisorApp.list(from: apps)
            self.repositories = .loaded(AppRepository.added(in: AppRepository.list(from: repositories), locale: locale))
        case let (.failure(failure), _), let (_, .failure(failure)):
            if self.repositories.value == nil {
                self.repositories = .failed(failure.message ?? Self.unknownError)
            }
        }
    }

    func isUsed(_ repository: AppRepository) -> Bool {
        repository.isUsed(by: installed)
    }

    /// What the server said went wrong, `nil` once the repository is added.
    func add(url: String, locale: Locale) async -> String? {
        if case let .failure(failure) = await host.apps(.addRepository(url: url)) {
            return failure.message ?? Self.unknownError
        }
        await load(locale: locale)
        return nil
    }

    func remove(_ repository: AppRepository, locale: Locale) async {
        guard !isUsed(repository) else {
            return
        }
        if case let .failure(failure) = await host.apps(.removeRepository(slug: repository.slug)) {
            error = failure.message ?? Self.unknownError
            return
        }
        await load(locale: locale)
    }
}
