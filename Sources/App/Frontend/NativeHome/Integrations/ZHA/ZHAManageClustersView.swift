import HADashboardPanelsKit
import Shared
import SwiftUI

/// The clusters of a Zigbee device (`zha-manage-clusters`): the cluster to look at, then its
/// attributes (`zha-cluster-attributes`: read one from the device, or write it, with the
/// manufacturer code to ask with when it has to be overridden) or its commands
/// (`zha-cluster-commands`: issue one with its parameters, once the required ones are filled in).
///
/// The frontend's commands tab also has a field for a manufacturer code, which it never sends;
/// it is left out here.
struct ZHAManageClustersView<Host: DashboardIntegrationsHost>: View {
    private enum Pane: String {
        case attributes
        case commands
    }

    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    private let device: ZHADevice
    @State private var clusters: DashboardSystemLoadState<[ZHACluster]> = .loading
    @State private var selectedCluster = ""
    @State private var pane: String? = Pane.attributes.rawValue
    @State private var attributes: [ZHAClusterItem] = []
    @State private var commands: [ZHAClusterItem] = []
    @State private var selectedAttribute = -1
    @State private var selectedCommand = -1
    @State private var attributeValue = ""
    @State private var manufacturerCode = ""
    @State private var commandData: [String: HADashboardValue] = [:]
    @State private var readState = HAProgressButtonState.idle
    @State private var error: String?

    init(host: Host, device: ZHADevice) {
        self.host = host
        self.device = device
    }

    private var cluster: ZHACluster? {
        clusters.value?.first { $0.id == selectedCluster }
    }

    var body: some View {
        Group {
            switch clusters {
            case .loading:
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: 120)
            case .failed:
                HAAlertView(FrontendStrings.uiPanelConfigZhaClustersLoadFailed, alertType: .error)
            case let .loaded(list):
                if list.isEmpty {
                    HAGroupedList {
                        HAGroupedListNote(FrontendStrings.uiPanelConfigZhaClustersNoClusters)
                    }
                } else {
                    HASelect(
                        label: FrontendStrings.uiPanelConfigZhaClustersHeader,
                        options: list.map { HASelectOption(id: $0.id, title: $0.name) },
                        selection: $selectedCluster
                    )
                    if let cluster {
                        Text(FrontendStrings.format(
                            FrontendStrings.uiPanelConfigZhaClustersClusterDescription,
                            [
                                "endpoint": String(cluster.endpointId),
                                "id": ZHACluster.hex(cluster.clusterId),
                                "type": cluster.type,
                            ]
                        ))
                        .haFont(.system(size: 14))
                        .foregroundStyle(.secondary)
                        HATabGroup(
                            tabs: [
                                HATabItem(
                                    id: Pane.attributes.rawValue,
                                    name: FrontendStrings.uiPanelConfigZhaClustersTabsAttributes
                                ),
                                HATabItem(
                                    id: Pane.commands.rawValue,
                                    name: FrontendStrings.uiPanelConfigZhaClustersTabsCommands
                                ),
                            ],
                            selection: $pane
                        )
                        if pane == Pane.commands.rawValue {
                            commandsPane(cluster)
                        } else {
                            attributesPane(cluster)
                        }
                    }
                }
            }
        }
        .integrationError($error)
        .task(id: device.ieee) {
            await loadClusters()
        }
        .task(id: selectedCluster) {
            await loadItems()
        }
    }

    @ViewBuilder
    private func attributesPane(_ cluster: ZHACluster) -> some View {
        Text(FrontendStrings.uiPanelConfigZhaClusterAttributesIntroduction)
            .haFont(.system(size: 14))
            .foregroundStyle(.secondary)
        HASelect(
            label: FrontendStrings.uiPanelConfigZhaClusterAttributesAttributesOfCluster,
            options: attributes.map { HASelectOption(id: $0.id, title: $0.label) },
            selection: Binding(get: { selectedAttribute }, set: {
                selectedAttribute = $0
                attributeValue = ""
            })
        )
        if attributes.contains(where: { $0.id == selectedAttribute }) {
            HAInput(label: FrontendStrings.uiPanelConfigZhaCommonValue, text: $attributeValue, keepsCase: true)
            HAInput(
                label: FrontendStrings.uiPanelConfigZhaCommonManufacturerCodeOverride,
                text: $manufacturerCode,
                type: .number
            )
            HStack(spacing: DesignSystem.Spaces.one) {
                Spacer(minLength: .zero)
                Button(FrontendStrings.uiPanelConfigZhaClusterAttributesWriteZigbeeAttribute) {
                    Task {
                        await write(address(cluster))
                    }
                }
                .buttonStyle(.haCompact(appearance: .plain))
                IntegrationProgressButton(
                    FrontendStrings.uiPanelConfigZhaClusterAttributesReadZigbeeAttribute,
                    state: readState
                ) {
                    Task {
                        await read(address(cluster))
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func commandsPane(_ cluster: ZHACluster) -> some View {
        Text(FrontendStrings.uiPanelConfigZhaClusterCommandsIntroduction)
            .haFont(.system(size: 14))
            .foregroundStyle(.secondary)
        HASelect(
            label: FrontendStrings.uiPanelConfigZhaClusterCommandsCommandsOfCluster,
            options: commands.map { HASelectOption(id: $0.id, title: $0.label) },
            selection: Binding(get: { selectedCommand }, set: {
                selectedCommand = $0
                commandData = [:]
            })
        )
        if let command = commands.first(where: { $0.id == selectedCommand }) {
            let fields = HADashboardFormField.fields(.array(command.schema))
            if !fields.isEmpty {
                DashboardFormView(fields: fields, data: $commandData)
            }
            HStack {
                Spacer(minLength: .zero)
                Button(FrontendStrings.uiPanelConfigZhaClusterCommandsIssueZigbeeCommand) {
                    Task {
                        await issue(command, on: cluster)
                    }
                }
                .buttonStyle(.haCompact())
                .disabled(!canIssue(command))
            }
        }
    }

    private func address(_ cluster: ZHACluster) -> ZHAAttributeAddress {
        ZHAAttributeAddress(
            ieee: device.ieee,
            endpointId: cluster.endpointId,
            clusterId: cluster.clusterId,
            clusterType: cluster.type,
            attribute: selectedAttribute,
            manufacturer: ZHAAttributeAddress.manufacturerCode(from: manufacturerCode)
        )
    }

    /// `_canIssueCommand`: the form was touched, and every required field holds something.
    private func canIssue(_ command: ZHAClusterItem) -> Bool {
        guard !commandData.isEmpty || command.schema.isEmpty else {
            return false
        }
        return command.schema.allSatisfy { field in
            guard field["required"]?.boolValue == true, let name = field["name"]?.stringValue else {
                return true
            }
            guard let value = commandData[name], !value.isNull else {
                return false
            }
            return value.stringValue != ""
        }
    }

    private func loadClusters() async {
        switch await host.integrations(.zha(.clusters(ieee: device.ieee))) {
        case let .success(value):
            let list = ZHACluster.list(from: value)
            clusters = .loaded(list)
            if !list.contains(where: { $0.id == selectedCluster }) {
                selectedCluster = list.first?.id ?? ""
            }
        case let .failure(failure):
            clusters = .failed(failure.message)
        }
    }

    private func loadItems() async {
        attributes = []
        commands = []
        attributeValue = ""
        commandData = [:]
        guard let cluster else {
            return
        }
        if case let .success(value) = await host.integrations(.zha(.clusterAttributes(
            ieee: device.ieee,
            endpointId: cluster.endpointId,
            clusterId: cluster.clusterId,
            clusterType: cluster.type
        ))) {
            attributes = ZHAClusterItem.list(from: value)
            selectedAttribute = attributes.first?.id ?? -1
        }
        if case let .success(value) = await host.integrations(.zha(.clusterCommands(
            ieee: device.ieee,
            endpointId: cluster.endpointId,
            clusterId: cluster.clusterId,
            clusterType: cluster.type
        ))) {
            commands = ZHAClusterItem.list(from: value)
            selectedCommand = commands.first?.id ?? -1
        }
    }

    private func read(_ address: ZHAAttributeAddress) async {
        readState = .inProgress
        switch await host.integrations(.zha(.readAttribute(address))) {
        case let .success(value):
            attributeValue = value.stringValue ?? value.boolValue.map(String.init) ?? ""
            readState = .success
        case .failure:
            readState = .failure
        }
        try? await Task.sleep(for: .seconds(2))
        readState = .idle
    }

    private func write(_ address: ZHAAttributeAddress) async {
        if case let .failure(failure) = await host.integrations(.zha(.writeAttribute(address, value: attributeValue))) {
            error = failure.message ?? panelStrings.errorLabel
        }
    }

    private func issue(_ command: ZHAClusterItem, on cluster: ZHACluster) async {
        let request = ZHAServerRequest.issueCommand(
            ieee: device.ieee,
            endpointId: cluster.endpointId,
            clusterId: cluster.clusterId,
            clusterType: cluster.type,
            command: command.id,
            commandType: command.type ?? "",
            parameters: commandData.isEmpty ? nil : .object(commandData)
        )
        if case let .failure(failure) = await host.integrations(.zha(request)) {
            error = failure.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return IntegrationPageScroll {
        ZHAManageClustersView(host: host, device: ZHADevice(ieee: DashboardZHAPreviewFixtures.plugIEEE, name: "Plug"))
    }
    .environmentObject(host.context)
}
