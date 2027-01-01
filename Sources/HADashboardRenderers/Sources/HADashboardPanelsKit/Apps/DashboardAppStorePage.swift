import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// The app store (`ha-config-apps-available`): the apps of each repository, searched by name, with
/// the check for updates and the ways to the repositories and the registries in the bar's menu.
public struct DashboardAppStorePage<Host: DashboardAppsHost>: View {
    @Environment(\.dashboardAppsStrings) private var strings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    @State private var store: DashboardSystemLoadState<AppStore> = .loading
    @State private var filter = ""
    @State private var isCheckingUpdates = false
    @State private var pushed: String?
    @State private var unavailableName = ""
    @State private var error: String?
    /// The repository the page's address asks to add, until it was asked about.
    @State private var repositoryURL: String?
    @State private var confirmation: IntegrationConfirmation?

    /// - Parameter repositoryURL: A repository to offer to add, when the store does not have it.
    public init(host: Host, repositoryURL: String? = nil) {
        self.host = host
        _repositoryURL = State(initialValue: repositoryURL)
    }

    public var body: some View {
        Group {
            switch store {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message ?? strings.errorLoading))
            case let .loaded(store):
                list(store)
            }
        }
        .navigationTitle(strings.storeTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button(strings.storeCheckUpdates) {
                        Task {
                            await checkForUpdates()
                        }
                    }
                    .disabled(isCheckingUpdates)
                    Button(strings.storeRepositories) {
                        push(AppsRoute.repositories.address, name: strings.storeRepositories)
                    }
                    Button(strings.storeRegistries) {
                        push(AppsRoute.registries.address, name: strings.storeRegistries)
                    }
                } label: {
                    Label(strings.menu, systemSymbol: .ellipsis)
                }
            }
        }
        .integrationPush($pushed) { _ in
            host.presentUnavailable(unavailableName)
        }
        .integrationConfirmation($confirmation)
        .integrationError($error)
        .task {
            await load()
            askToAddRepository()
        }
    }

    private func list(_ store: AppStore) -> some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                ForEach(store.sections(filter: filter, locale: locale)) { section in
                    if section.apps.isEmpty {
                        Text(strings.storeNoResultsFound(section.repository.name))
                            .haFont(.system(size: 14))
                            .foregroundStyle(.secondary)
                    } else {
                        IntegrationSectionHeader(section.repository.name)
                        ForEach(section.apps) { app in
                            AppCardView(host: host, app: app, isStoreListing: true) {
                                push(
                                    AppsRoute.app(slug: app.slug, tab: .info, isFromStore: true).address,
                                    name: app.displayName
                                )
                            }
                        }
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
        .searchable(text: $filter)
        .refreshable {
            await load()
        }
    }

    private func push(_ path: String, name: String) {
        unavailableName = name
        pushed = path
    }

    private func load() async {
        switch await host.apps(.store) {
        case let .success(value):
            store = .loaded(AppStore(value: value))
        case let .failure(failure):
            if store.value == nil {
                store = .failed(failure.message)
            }
        }
    }

    /// Asks once whether to add the repository of the page's address, unless the store has it
    /// (`_addRepository`).
    private func askToAddRepository() {
        guard let store = store.value, let url = repositoryURL else {
            return
        }
        repositoryURL = nil
        guard !store.repositories.contains(where: { $0.source == url }) else {
            return
        }
        confirmation = IntegrationConfirmation(
            title: strings.myAddRepositoryTitle,
            text: strings.myAddRepositoryStoreDescription(url),
            confirm: strings.repositoriesAdd,
            isDestructive: false
        ) {
            if case let .failure(failure) = await host.apps(.addRepository(url: url)) {
                error = failure.message ?? panelStrings.errorLabel
                return
            }
            await load()
        }
    }

    /// `checkForAppUpdates`, then the store read again.
    private func checkForUpdates() async {
        isCheckingUpdates = true
        defer {
            isCheckingUpdates = false
        }
        if case let .failure(failure) = await host.apps(.reloadStore) {
            error = failure.message ?? panelStrings.errorLabel
            return
        }
        await load()
    }
}

#Preview {
    let host = DashboardAppsPreviewFixtures.host()
    return NavigationStack {
        DashboardAppStorePage(host: host)
    }
    .appsDestination(host: host)
    .environmentObject(host.context)
}
