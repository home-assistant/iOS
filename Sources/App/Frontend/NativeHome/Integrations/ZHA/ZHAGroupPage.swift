import HADashboardPanelsKit
import Shared
import SwiftUI

/// A Zigbee group's page (`zha-group-page`): its name, id and how many devices it has, its
/// members, which can be ticked and removed, and the button that adds devices in a sheet. The
/// bar's button deletes the group.
///
/// The frontend deletes a group as soon as its button is pressed. Deleting cannot be taken back,
/// so here it asks first.
struct ZHAGroupPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    private let groupId: Int
    @State private var state = DashboardSystemLoadState<ZHAGroup>.loading
    @State private var selection: Set<String> = []
    @State private var isRemoving = false
    @State private var isAdding = false
    @State private var confirmation: IntegrationConfirmation?
    @State private var error: String?

    init(host: Host, groupId: Int) {
        self.host = host
        self.groupId = groupId
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case .failed:
                HAEmptyStateView(
                    icon: .alertCircleOutlineIcon,
                    description: FrontendStrings.uiPanelConfigZhaGroupsGroupNotFound
                ) {}
            case let .loaded(group):
                content(group)
            }
        }
        .navigationTitle(state.value?.name ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if state.value != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .destructive) {
                        confirmation = IntegrationConfirmation(
                            title: FrontendStrings.uiPanelConfigZhaGroupsDelete,
                            text: state.value?.name,
                            confirm: integrationsStrings.delete
                        ) {
                            await delete()
                        }
                    } label: {
                        Label(FrontendStrings.uiPanelConfigZhaGroupsDelete, systemSymbol: .trash)
                    }
                }
            }
        }
        .sheet(isPresented: $isAdding) {
            if let group = state.value {
                NavigationStack {
                    ZHAAddGroupMembersSheet(host: host, group: group) { changed in
                        state = .loaded(changed)
                        selection = []
                    }
                }
                .modifier(host.surroundings())
            }
        }
        .integrationConfirmation($confirmation)
        .integrationError($error)
        .task {
            await load()
        }
    }

    private func content(_ group: ZHAGroup) -> some View {
        IntegrationPageScroll {
            HAGroupedList(header: FrontendStrings.uiPanelConfigZhaGroupsGroupInfo) {
                HAListItemValue(label: integrationsStrings.name, value: group.name)
                HAListItemValue(label: FrontendStrings.uiPanelConfigZhaGroupsGroupId, value: group.formattedId)
                HAListItemValue(
                    label: FrontendStrings.uiPanelConfigZhaGroupsMembers,
                    value: String(group.members.count)
                )
            }
            IntegrationSectionHeader(FrontendStrings.uiPanelConfigZhaGroupsMembers)
            ZHADeviceEndpointList(
                endpoints: group.members,
                emptyText: FrontendStrings.uiPanelConfigZhaGroupsNoMembers,
                selection: group.members.isEmpty ? nil : $selection
            )
            HStack(spacing: DesignSystem.Spaces.one) {
                Spacer(minLength: .zero)
                if !group.members.isEmpty {
                    Button(FrontendStrings.uiPanelConfigZhaGroupsRemoveMembers) {
                        Task {
                            await removeMembers(of: group)
                        }
                    }
                    .buttonStyle(.haCompact(.danger, appearance: .plain))
                    .disabled(selection.isEmpty || isRemoving)
                }
                Button {
                    isAdding = true
                } label: {
                    Label(FrontendStrings.uiPanelConfigZhaGroupsAddMembers, systemSymbol: .plus)
                }
                .buttonStyle(.haCompact())
            }
        }
    }

    private func load() async {
        switch await host.integrations(.zha(.group(id: groupId))) {
        case let .success(value):
            state = ZHAGroup(value: value).map { .loaded($0) } ?? .failed(nil)
        case let .failure(failure):
            if state.value == nil {
                state = .failed(failure.message)
            }
        }
    }

    private func removeMembers(of group: ZHAGroup) async {
        isRemoving = true
        defer { isRemoving = false }
        let members = group.members.filter { selection.contains($0.id) }.map(\.member)
        switch await host.integrations(.zha(.removeGroupMembers(groupId: groupId, members: members))) {
        case let .success(value):
            if let changed = ZHAGroup(value: value) {
                state = .loaded(changed)
            }
            selection = []
        case let .failure(failure):
            error = failure.message ?? panelStrings.errorLabel
        }
    }

    private func delete() async {
        switch await host.integrations(.zha(.removeGroups(ids: [groupId]))) {
        case .success:
            dismiss()
        case let .failure(failure):
            error = failure.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ZHAGroupPage(host: host, groupId: 2)
    }
    .environmentObject(host.context)
}
