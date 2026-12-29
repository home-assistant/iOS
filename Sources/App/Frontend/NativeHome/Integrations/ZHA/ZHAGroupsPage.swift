import HADashboardPanelsKit
import Shared
import SwiftUI

/// The groups of the Zigbee network (`zha-groups-dashboard`), which the frontend draws as a
/// table: here a list that can be searched, each group with its id and how many devices are in
/// it, leading to its page. The bar's button creates a group.
struct ZHAGroupsPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<[ZHAGroup]>.loading
    @State private var search = ""
    @State private var pushed: String?

    init(host: Host) {
        self.host = host
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case .failed:
                DashboardSystemLoadingView(failure: .some(FrontendStrings.uiPanelConfigZhaGroupsLoadFailed))
            case let .loaded(groups):
                let shown = groups.filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) }
                IntegrationPageScroll {
                    HAGroupedList {
                        if shown.isEmpty {
                            HAGroupedListNote(FrontendStrings.uiPanelConfigZhaGroupsGroupNotFound)
                        }
                        ForEach(shown) { group in
                            IntegrationLinkRow(
                                path: ZHARoute.group(id: group.groupId).address,
                                headline: group.name,
                                supportingText: "\(FrontendStrings.uiPanelConfigZhaGroupsGroupId): \(group.formattedId) · "
                                    + "\(FrontendStrings.uiPanelConfigZhaGroupsMembers): \(group.members.count)",
                                icon: .folderMultipleOutlineIcon,
                                onUnavailable: { host.presentUnavailable(group.name) }
                            )
                        }
                    }
                }
                .searchable(text: $search, prompt: integrationsStrings.search)
                .refreshable {
                    await load()
                }
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigZhaGroupsCaption)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    pushed = ZHARoute.addGroup.address
                } label: {
                    Label(FrontendStrings.uiPanelConfigZhaGroupsAddGroup, systemSymbol: .plus)
                }
            }
        }
        .integrationPush($pushed) { _ in host.presentUnavailable(FrontendStrings.uiPanelConfigZhaGroupsAddGroup) }
        // Read again each time the page comes back, so a group made or deleted meanwhile shows.
        .onAppear {
            Task {
                await load()
            }
        }
    }

    private func load() async {
        switch await host.integrations(.zha(.groups)) {
        case let .success(value):
            state = .loaded(ZHAGroup.list(from: value))
        case let .failure(failure):
            if state.value == nil {
                state = .failed(failure.message)
            }
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ZHAGroupsPage(host: host)
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
