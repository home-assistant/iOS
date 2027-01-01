import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// The repositories the app store reads (`ha-config-apps-repositories`): the added ones, each
/// removed after asking unless an installed app comes from it, and the way to add one.
public struct DashboardAppRepositoriesPage<Host: DashboardAppsHost>: View {
    @Environment(\.dashboardAppsStrings) private var strings
    @Environment(\.locale) private var locale
    @StateObject private var model: DashboardAppRepositoriesModel<Host>
    private let host: Host
    @State private var isAdding = false
    @State private var confirmation: IntegrationConfirmation?

    public init(host: Host) {
        self.host = host
        _model = StateObject(wrappedValue: DashboardAppRepositoriesModel(host: host))
    }

    public var body: some View {
        Group {
            switch model.repositories {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(repositories):
                if repositories.isEmpty {
                    HAEmptyStateView(icon: .puzzleIcon, heading: strings.repositoriesNoRepositories) {}
                } else {
                    list(repositories)
                }
            }
        }
        .navigationTitle(strings.storeRepositories)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if model.repositories.value != nil {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isAdding = true
                    } label: {
                        Label(strings.repositoriesAddTitle, systemSymbol: .plus)
                    }
                }
            }
        }
        .sheet(isPresented: $isAdding) {
            AppRepositoryAddSheet { url in
                await model.add(url: url, locale: locale)
            }
            .modifier(host.surroundings())
        }
        .integrationConfirmation($confirmation)
        .integrationError($model.error)
        .task {
            await model.load(locale: locale)
        }
    }

    private func list(_ repositories: [AppRepository]) -> some View {
        IntegrationPageScroll {
            HAGroupedList {
                ForEach(repositories) { repository in
                    AppRemovableRow(
                        headline: repository.name,
                        details: [repository.maintainer ?? "", repository.url ?? ""],
                        removeLabel: strings.repositoriesRemove,
                        reasonToKeep: model.isUsed(repository) ? strings.repositoriesUsed : nil
                    ) {
                        confirmation = IntegrationConfirmation(
                            title: strings.repositoriesRemove,
                            text: strings.repositoriesConfirmRemove(
                                repository.name.isEmpty ? repository.slug : repository.name
                            ),
                            confirm: strings.repositoriesRemove
                        ) {
                            await model.remove(repository, locale: locale)
                        }
                    }
                }
            }
        }
        .refreshable {
            await model.load(locale: locale)
        }
    }
}

#Preview {
    let host = DashboardAppsPreviewFixtures.host()
    return NavigationStack {
        DashboardAppRepositoriesPage(host: host)
    }
    .appsDestination(host: host)
    .environmentObject(host.context)
}
