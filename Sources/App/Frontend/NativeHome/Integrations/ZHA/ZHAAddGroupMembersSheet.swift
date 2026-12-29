import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that adds devices to a Zigbee group (`dialog-zha-add-group-members`), in a sheet
/// with a navigation stack of its own: the endpoints that can be in a group and are not in this
/// one yet, which can be searched and ticked, and the button that adds them.
struct ZHAAddGroupMembersSheet<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    private let group: ZHAGroup
    private let onAdded: (ZHAGroup) -> Void
    @State private var state = DashboardSystemLoadState<[ZHADeviceEndpoint]>.loading
    @State private var selection: Set<String> = []
    @State private var search = ""
    @State private var isAdding = false
    @State private var error: String?

    /// - Parameter onAdded: told the group as it is once the devices are in it.
    init(host: Host, group: ZHAGroup, onAdded: @escaping (ZHAGroup) -> Void) {
        self.host = host
        self.group = group
        self.onAdded = onAdded
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(endpoints):
                let available = endpoints.filter { endpoint in !group.members.contains { $0.id == endpoint.id } }
                let shown = available.filter {
                    search.isEmpty || $0.device.displayName.localizedCaseInsensitiveContains(search)
                }
                IntegrationPageScroll {
                    ZHADeviceEndpointList(
                        endpoints: shown,
                        emptyText: available.isEmpty ? FrontendStrings
                            .uiPanelConfigZhaGroupsNoDevicesToAdd : FrontendStrings
                            .uiPanelConfigZhaGroupsNoDevicesFound,
                        selection: $selection
                    )
                }
                .searchable(text: $search, prompt: integrationsStrings.search)
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigZhaGroupsAddMembers)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(panelStrings.cancelLabel) {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(FrontendStrings.uiPanelConfigZhaGroupsAddMembers) {
                    Task {
                        await add()
                    }
                }
                .disabled(selection.isEmpty || isAdding)
            }
        }
        .interactiveDismissDisabled(isAdding)
        .integrationError($error)
        .task {
            switch await host.integrations(.zha(.groupableDevices)) {
            case let .success(value):
                state = .loaded(ZHADeviceEndpoint.list(from: value))
            case let .failure(failure):
                state = .failed(failure.message)
            }
        }
    }

    private func add() async {
        isAdding = true
        defer { isAdding = false }
        let members = (state.value ?? []).filter { selection.contains($0.id) }.map(\.member)
        switch await host.integrations(.zha(.addGroupMembers(groupId: group.groupId, members: members))) {
        case let .success(value):
            if let changed = ZHAGroup(value: value) {
                onAdded(changed)
            }
            dismiss()
        case let .failure(failure):
            error = failure.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ZHAAddGroupMembersSheet(host: host, group: ZHAGroup(name: "All plugs", groupId: 5)) { _ in }
    }
    .environmentObject(host.context)
}
