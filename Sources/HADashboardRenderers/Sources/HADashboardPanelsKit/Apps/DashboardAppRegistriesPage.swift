import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// The logins for container registries (`ha-config-apps-registries`): each registry with its
/// user, removed after asking, and the way to add one.
public struct DashboardAppRegistriesPage<Host: DashboardAppsHost>: View {
    @Environment(\.dashboardAppsStrings) private var strings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @StateObject private var model: DashboardAppRegistriesModel<Host>
    private let host: Host
    @State private var isAdding = false
    @State private var confirmation: IntegrationConfirmation?

    public init(host: Host) {
        self.host = host
        _model = StateObject(wrappedValue: DashboardAppRegistriesModel(host: host))
    }

    public var body: some View {
        Group {
            switch model.registries {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(registries):
                if registries.isEmpty {
                    HAEmptyStateView(icon: .keyIcon, heading: strings.registriesNoRegistries) {}
                } else {
                    list(registries)
                }
            }
        }
        .navigationTitle(strings.storeRegistries)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if model.registries.value != nil {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isAdding = true
                    } label: {
                        Label(strings.registriesAddTitle, systemSymbol: .plus)
                    }
                }
            }
        }
        .sheet(isPresented: $isAdding) {
            AppRegistryAddSheet { login in
                await model.add(login)
            }
            .modifier(host.surroundings())
        }
        .integrationConfirmation($confirmation)
        .alert(
            strings.registriesFailedToRemove,
            isPresented: Binding(get: { model.error != nil }, set: {
                if !$0 {
                    model.error = nil
                }
            }),
            presenting: model.error
        ) { _ in
            Button(panelStrings.closeLabel, role: .cancel) {}
        } message: { error in
            Text(error)
        }
        .task {
            await model.load()
        }
    }

    private func list(_ registries: [ContainerRegistry]) -> some View {
        IntegrationPageScroll {
            HAGroupedList {
                ForEach(registries) { registry in
                    AppRemovableRow(
                        headline: registry.host,
                        details: [registry.username],
                        removeLabel: strings.registriesRemove
                    ) {
                        confirmation = IntegrationConfirmation(
                            title: strings.registriesRemove,
                            text: strings.registriesConfirmRemove(registry.host),
                            confirm: strings.registriesRemove
                        ) {
                            await model.remove(registry)
                        }
                    }
                }
            }
        }
        .refreshable {
            await model.load()
        }
    }
}

#Preview {
    let host = DashboardAppsPreviewFixtures.host()
    return NavigationStack {
        DashboardAppRegistriesPage(host: host)
    }
    .appsDestination(host: host)
    .environmentObject(host.context)
}
