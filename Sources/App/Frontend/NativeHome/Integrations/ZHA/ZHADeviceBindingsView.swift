import HADashboardPanelsKit
import Shared
import SwiftUI

/// The bindings of a Zigbee device (`zha-device-bindings-pane`): bind it to another device or
/// unbind it (`zha-device-binding-control`), and bind some of its output clusters to a group or
/// unbind them (`zha-group-binding-control`). Each part is shown when there is something to bind
/// to.
struct ZHADeviceBindingsView<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    private let device: ZHADevice
    @State private var isLoaded = false
    @State private var hasFailed = false
    @State private var bindable: [ZHADevice] = []
    @State private var groups: [ZHAGroup] = []
    @State private var clusters: [ZHACluster] = []
    @State private var target = ""
    @State private var groupId = -1
    @State private var selectedClusters: [String] = []
    @State private var isWorking = false
    @State private var error: String?

    init(host: Host, device: ZHADevice) {
        self.host = host
        self.device = device
    }

    var body: some View {
        Group {
            if !isLoaded {
                ProgressView()
                    .frame(maxWidth: .infinity, minHeight: 120)
            } else if hasFailed {
                HAAlertView(FrontendStrings.uiPanelConfigZhaDevicePageBindingsError, alertType: .error)
            } else if bindable.isEmpty, groups.isEmpty {
                HAGroupedList {
                    HAGroupedListNote(FrontendStrings.uiPanelConfigZhaDevicePageNoBindings)
                }
            } else {
                if !bindable.isEmpty {
                    deviceBinding
                }
                if !groups.isEmpty {
                    groupBinding
                }
            }
        }
        .integrationError($error)
        .task(id: device.ieee) {
            await load()
        }
    }

    @ViewBuilder
    private var deviceBinding: some View {
        IntegrationSectionHeader(FrontendStrings.uiPanelConfigZhaDeviceBindingHeader)
        Text(FrontendStrings.uiPanelConfigZhaDeviceBindingIntroduction)
            .haFont(.system(size: 14))
            .foregroundStyle(.secondary)
        HASelect(
            label: FrontendStrings.uiPanelConfigZhaDeviceBindingPickerLabel,
            options: bindable.map { HASelectOption(id: $0.ieee, title: $0.displayName) },
            selection: $target
        )
        HStack(spacing: DesignSystem.Spaces.one) {
            Spacer(minLength: .zero)
            Button(FrontendStrings.uiPanelConfigZhaDeviceBindingUnbind) {
                perform(.unbindDevices(sourceIEEE: device.ieee, targetIEEE: target))
            }
            .buttonStyle(.haCompact(appearance: .plain))
            .disabled(target.isEmpty || isWorking)
            Button(FrontendStrings.uiPanelConfigZhaDeviceBindingBind) {
                perform(.bindDevices(sourceIEEE: device.ieee, targetIEEE: target))
            }
            .buttonStyle(.haCompact())
            .disabled(target.isEmpty || isWorking)
        }
    }

    @ViewBuilder
    private var groupBinding: some View {
        let chosen = clusters.filter { selectedClusters.contains($0.id) }
        let canBind = groupId >= 0 && !chosen.isEmpty && !isWorking
        IntegrationSectionHeader(FrontendStrings.uiPanelConfigZhaGroupBindingHeader)
        Text(FrontendStrings.uiPanelConfigZhaGroupBindingIntroduction)
            .haFont(.system(size: 14))
            .foregroundStyle(.secondary)
        HASelect(
            label: FrontendStrings.uiPanelConfigZhaGroupBindingGroupPickerLabel,
            options: groups.map { HASelectOption(id: $0.groupId, title: $0.name) },
            selection: $groupId
        )
        HACheckboxList(
            label: FrontendStrings.uiPanelConfigZhaGroupBindingClusterSelectionHelp,
            options: clusters.map {
                HAChoiceOption(
                    id: $0.id,
                    label: "\($0.name) (Endpoint id: \($0.endpointId), Id: \(ZHACluster.hex($0.clusterId)), "
                        + "Type: \($0.type))"
                )
            },
            selection: $selectedClusters
        )
        HStack(spacing: DesignSystem.Spaces.one) {
            Spacer(minLength: .zero)
            Button(FrontendStrings.uiPanelConfigZhaGroupBindingUnbindButtonLabel) {
                perform(.unbindDeviceFromGroup(ieee: device.ieee, groupId: groupId, clusters: chosen))
            }
            .buttonStyle(.haCompact(appearance: .plain))
            .disabled(!canBind)
            Button(FrontendStrings.uiPanelConfigZhaGroupBindingBindButtonLabel) {
                perform(.bindDeviceToGroup(ieee: device.ieee, groupId: groupId, clusters: chosen))
            }
            .buttonStyle(.haCompact())
            .disabled(!canBind)
        }
    }

    private func perform(_ request: ZHAServerRequest) {
        Task {
            isWorking = true
            defer { isWorking = false }
            if case let .failure(failure) = await host.integrations(.zha(request)) {
                error = failure.message ?? panelStrings.errorLabel
            }
        }
    }

    /// The coordinator binds to nothing; the groups are bound from a device's output clusters.
    private func load() async {
        hasFailed = false
        if device.deviceType != .coordinator {
            switch await host.integrations(.zha(.bindableDevices(ieee: device.ieee))) {
            case let .success(value):
                bindable = ZHADevice.list(from: value)
                    .sorted { $0.displayName.localizedCompare($1.displayName) == .orderedAscending }
            case .failure:
                hasFailed = true
            }
        }
        switch await host.integrations(.zha(.groups)) {
        case let .success(value):
            groups = ZHAGroup.list(from: value)
        case .failure:
            hasFailed = true
        }
        if case let .success(value) = await host.integrations(.zha(.clusters(ieee: device.ieee))) {
            clusters = ZHACluster.list(from: value).filter { $0.type.lowercased() == "out" }
        }
        isLoaded = true
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return IntegrationPageScroll {
        ZHADeviceBindingsView(host: host, device: ZHADevice(ieee: DashboardZHAPreviewFixtures.plugIEEE, name: "Plug"))
    }
    .environmentObject(host.context)
}
