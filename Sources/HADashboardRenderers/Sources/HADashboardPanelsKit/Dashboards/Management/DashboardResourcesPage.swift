import HADashboardUIKit
import SwiftUI

/// The dashboards' resources (`ha-config-lovelace-resources`): the modules and stylesheets custom
/// cards are loaded from, each by its address and type. A row opens the resource to change it, a
/// swipe or its menu deletes it after asking, and the bar's button adds one. Resources written in
/// YAML are only listed, and in safe mode there are none to show.
public struct DashboardResourcesPage<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var allStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<[DashboardResource]>.loading
    @State private var mode = DashboardConfigMode.unknown
    @State private var editing: DashboardResourceRequest?
    @State private var deleting: DashboardResource?
    @State private var notice: DashboardsNotice?

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardsManagementStrings {
        allStrings.management
    }

    private var isAdmin: Bool {
        host.context.hass.user?.isAdmin == true
    }

    public var body: some View {
        Group {
            if host.context.hass.isRecoveryMode {
                HAEmptyStateView(
                    icon: .alertCircleOutlineIcon,
                    heading: strings.resourcesUnavailable,
                    description: strings.resourcesUnavailableSafeMode
                ) {}
            } else {
                switch state {
                case let .loaded(resources):
                    list(resources)
                case .loading:
                    DashboardSystemLoadingView(failure: nil)
                case let .failed(message):
                    DashboardSystemLoadingView(failure: .some(message))
                }
            }
        }
        .navigationTitle(strings.resourcesCaption)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            if isAdmin, !host.context.hass.isRecoveryMode {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        guard canChange() else {
                            return
                        }
                        editing = DashboardResourceRequest(resource: nil)
                    } label: {
                        Label(strings.addResource, systemSymbol: .plus)
                    }
                }
            }
        }
        .task {
            await load()
        }
        .sheet(item: $editing) { request in
            DashboardResourceDetailSheet(host: host, resource: request.resource) {
                await load()
            }
            .modifier(host.surroundings())
        }
        .alert(
            notice?.title ?? "",
            isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }),
            presenting: notice
        ) { _ in
            Button(allStrings.common.ok, role: .cancel) {}
        } message: { notice in
            Text(notice.text)
        }
    }

    @ViewBuilder
    private func list(_ resources: [DashboardResource]) -> some View {
        if resources.isEmpty {
            HAEmptyStateView(icon: .codeBracesIcon, description: strings.noResources) {}
        } else {
            HAInsetList {
                ForEach(resources) { resource in
                    Button {
                        guard isAdmin, canChange() else {
                            return
                        }
                        editing = DashboardResourceRequest(resource: resource)
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            // An address reads left to right in every language.
                            Text(resource.url)
                                .haTextStyle(.primary)
                                .environment(\.layoutDirection, .leftToRight)
                            Text(strings.resourceTypeName(resource.type))
                                .haFont(.footnote)
                                .haTextStyle(.secondary)
                        }
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        if isAdmin {
                            // Without the destructive role, which takes the row away, and the question
                            // on it, before it is answered.
                            Button(allStrings.common.delete) {
                                if canChange() {
                                    deleting = resource
                                }
                            }
                            .tint(.red)
                        }
                    }
                    .confirmationDialog(
                        strings.resourceConfirmDeleteTitle,
                        isPresented: .asking($deleting, about: resource),
                        titleVisibility: .visible
                    ) {
                        Button(allStrings.common.delete, role: .destructive) {
                            Task {
                                await delete(resource)
                            }
                        }
                        Button(allStrings.common.cancel, role: .cancel) {}
                    } message: {
                        Text(strings.resourceConfirmDeleteText(resource.url))
                    }
                }
            }
            .refreshable {
                await load()
            }
        }
    }

    /// Resources written in YAML cannot be changed from here, which is said instead.
    private func canChange() -> Bool {
        guard mode == .storage else {
            notice = DashboardsNotice(title: strings.resourcesCaption, text: strings.resourcesCantEditYAML)
            return false
        }
        return true
    }

    private func load() async {
        async let resourcesAnswer = host.dashboards(.resources)
        async let infoAnswer = host.dashboards(.lovelaceInfo)
        let (resourcesResult, infoResult) = await (resourcesAnswer, infoAnswer)
        switch resourcesResult {
        case let .success(value):
            mode = DashboardConfigMode(serverValue: (try? infoResult.get())?["resource_mode"]?.stringValue)
            state = .loaded(DashboardResource.resources(value))
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
    }

    private func delete(_ resource: DashboardResource) async {
        if case let .failure(error) = await host.dashboards(.deleteResource(id: resource.id)) {
            notice = DashboardsNotice(
                title: strings.resourceConfirmDeleteTitle,
                text: error.message ?? allStrings.common.unknownError
            )
        }
        await load()
    }
}

#Preview {
    NavigationStack {
        DashboardResourcesPage(host: DashboardPanelsPreviewHost())
    }
}
