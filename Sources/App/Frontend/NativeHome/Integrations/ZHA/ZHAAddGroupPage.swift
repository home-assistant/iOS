import HADashboardPanelsKit
import SwiftUI

/// The page that creates a Zigbee group (`zha-add-group-page`): its name, an id of the user's
/// choice or none to let the server choose, the endpoints to put in it, and the button that
/// creates it, which waits for a name. Once created the page is left for the groups.
struct ZHAAddGroupPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var name = ""
    @State private var groupId = ""
    @State private var endpoints: [ZHADeviceEndpoint] = []
    @State private var selection: Set<String> = []
    @State private var isCreating = false
    @State private var error: String?

    init(host: Host) {
        self.host = host
    }

    private var strings: DashboardZHAStrings {
        integrationsStrings.zha
    }

    var body: some View {
        IntegrationPageScroll {
            IntegrationSectionHeader(strings.groupsGroupInfo)
            HAInput(label: strings.groupsGroupNamePlaceholder, text: $name)
            HAInput(label: strings.groupsGroupIdPlaceholder, text: $groupId, type: .number)
            IntegrationSectionHeader(strings.groupsAddMembers)
            ZHADeviceEndpointList(
                endpoints: endpoints,
                emptyText: strings.groupsNoDevicesToAdd,
                selection: $selection
            )
        }
        .dashboardBottomButtons {
            HAProgressButton(strings.groupsCreate, state: isCreating ? .inProgress : .idle) {
                Task {
                    await create()
                }
            }
            .disabled(name.isEmpty || isCreating)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle(strings.groupsCreateGroup)
        .navigationBarTitleDisplayMode(.inline)
        .integrationError($error)
        .task {
            if case let .success(value) = await host.integrations(.zha(.groupableDevices)) {
                endpoints = ZHADeviceEndpoint.list(from: value)
            }
        }
    }

    /// As the frontend: the id is read as a whole number when there is one, and the members are
    /// always sent, even when none is ticked.
    private func create() async {
        isCreating = true
        defer { isCreating = false }
        let members = endpoints.filter { selection.contains($0.id) }.map(\.member)
        let id = Int(groupId.trimmingCharacters(in: .whitespaces))
        switch await host.integrations(.zha(.addGroup(name: name, id: id, members: members))) {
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
        ZHAAddGroupPage(host: host)
    }
    .environmentObject(host.context)
}
