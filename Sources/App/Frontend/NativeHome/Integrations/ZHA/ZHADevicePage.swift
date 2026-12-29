import HADashboardPanelsKit
import Shared
import SwiftUI

/// A Zigbee device's own page (`zha-device-page`): what the device is (`zha-device-summary-card`:
/// its addresses, type, power source and when it was last seen, with the button that reconfigures
/// it, or shows the network for the coordinator), and under the frontend's tabs its clusters with
/// their attributes and commands, its bindings to devices and groups, its Zigbee signature, and
/// for a router or the coordinator its neighbours. The bar's menu adds devices through this one,
/// shows it in the network, and removes it from the network after asking, as the frontend asks.
struct ZHADevicePage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardPanelNow) private var now
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    private let ieee: String
    @State private var state = DashboardSystemLoadState<ZHADevice>.loading
    @State private var tab: String?
    @State private var isReconfiguring = false
    @State private var confirmation: IntegrationConfirmation?
    @State private var error: String?
    @State private var pushed: String?

    init(host: Host, ieee: String, tab: ZHADeviceTab? = nil) {
        self.host = host
        self.ieee = ieee
        _tab = State(initialValue: tab?.rawValue)
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case .failed:
                HAEmptyStateView(
                    icon: .alertCircleOutlineIcon,
                    description: FrontendStrings.uiPanelConfigZhaDevicePageNotFound
                ) {}
            case let .loaded(device):
                content(device)
            }
        }
        .navigationTitle(state.value?.displayName ?? FrontendStrings.uiPanelConfigZhaDevicePageHeading)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let device = state.value, device.canAddDevicesVia || !device.isActiveCoordinator {
                ToolbarItem(placement: .topBarTrailing) {
                    menu(device)
                }
            }
        }
        .sheet(isPresented: $isReconfiguring) {
            if let device = state.value {
                NavigationStack {
                    ZHAReconfigureSheet(host: host, device: device)
                }
                .modifier(host.surroundings())
            }
        }
        .integrationPush($pushed) { _ in
            host.presentUnavailable(FrontendStrings.uiDialogsZhaDeviceInfoButtonsViewNetwork)
        }
        .integrationConfirmation($confirmation)
        .integrationError($error)
        .task(id: ieee) {
            await load()
        }
    }

    private func menu(_ device: ZHADevice) -> some View {
        Menu {
            if device.canAddDevicesVia {
                Button {
                    pushed = ZHARoute.add(viaIEEE: device.ieee).address
                } label: {
                    Label(FrontendStrings.uiDialogsZhaDeviceInfoButtonsAdd, systemSymbol: .plus)
                }
            }
            if !device.isActiveCoordinator {
                if device.deviceType != .greenPower {
                    Button {
                        viewNetwork(device)
                    } label: {
                        Label(
                            FrontendStrings.uiDialogsZhaDeviceInfoButtonsViewNetwork,
                            systemSymbol: .point3ConnectedTrianglepathDotted
                        )
                    }
                }
                Button(role: .destructive) {
                    confirmation = IntegrationConfirmation(
                        title: FrontendStrings.uiDialogsZhaDeviceInfoConfirmationsRemoveTitle,
                        text: FrontendStrings.uiDialogsZhaDeviceInfoConfirmationsRemoveText,
                        confirm: integrationsStrings.remove
                    ) {
                        await remove(device)
                    }
                } label: {
                    Label(FrontendStrings.uiDialogsZhaDeviceInfoButtonsRemove, systemSymbol: .trash)
                }
            }
        } label: {
            Label(integrationsStrings.menu, systemSymbol: .ellipsisCircle)
        }
    }

    private func content(_ device: ZHADevice) -> some View {
        let tabs = device.pageTabs
        let current = tabs.first { $0.rawValue == tab } ?? tabs.first ?? .signature
        return IntegrationPageScroll {
            if device.userGivenName?.isEmpty == false {
                Text(device.name)
                    .haFont(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
            HAGroupedList(header: FrontendStrings.uiPanelConfigZhaDevicePageInformation) {
                HAListItemValue(label: FrontendStrings.uiPanelConfigZhaDevicePageIeee, value: device.ieee)
                if device.deviceType != .greenPower {
                    HAListItemValue(
                        label: FrontendStrings.uiPanelConfigZhaDevicePageNwk,
                        value: device.formattedNWK ?? ""
                    )
                } else if let sourceId = device.greenPowerSourceId {
                    HAListItemValue(label: FrontendStrings.uiPanelConfigZhaDevicePageSrcId, value: sourceId)
                }
                HAListItemValue(
                    label: FrontendStrings.uiPanelConfigZhaVisualizationDeviceType,
                    value: ZHAWords.deviceType(device.deviceType)
                )
                HAListItemValue(
                    label: FrontendStrings.uiDialogsZhaDeviceInfoPowerSource,
                    value: device.powerSource ?? FrontendStrings.uiDialogsZhaDeviceInfoUnknown
                )
                HAListItemValue(label: FrontendStrings.uiDialogsZhaDeviceInfoLastSeen, value: lastSeen(device))
                if device.deviceType != .greenPower {
                    if device.isActiveCoordinator {
                        HAListItemButton(
                            headline: FrontendStrings.uiDialogsZhaDeviceInfoButtonsViewNetwork,
                            icon: .familyTreeIcon
                        ) {
                            viewNetwork(device)
                        }
                    } else {
                        HAListItemButton(
                            headline: FrontendStrings.uiDialogsZhaDeviceInfoButtonsReconfigure,
                            icon: .cogRefreshIcon,
                            endIcon: nil
                        ) {
                            isReconfiguring = true
                        }
                    }
                }
            }
            if tabs.count > 1 {
                HATabGroup(
                    tabs: tabs.map { HATabItem(id: $0.rawValue, name: ZHAWords.deviceTab($0)) },
                    selection: Binding(get: { current.rawValue }, set: { tab = $0 })
                )
            }
            switch current {
            case .clusters:
                ZHAManageClustersView(host: host, device: device)
            case .bindings:
                ZHADeviceBindingsView(host: host, device: device)
            case .signature:
                Text(FrontendStrings.uiPanelConfigZhaDevicePageTabDescriptionsSignature)
                    .haFont(.system(size: 14))
                    .foregroundStyle(.secondary)
                HACodeText(signature(device))
            case .neighbors:
                ZHADeviceNeighborsView(host: host, device: device)
            }
        }
        .refreshable {
            await load()
        }
    }

    /// When the device was last heard from, counted back from now; the server's own text when it
    /// is no date; "Unknown" when there is none.
    private func lastSeen(_ device: ZHADevice) -> String {
        guard let text = device.lastSeen, !text.isEmpty else {
            return FrontendStrings.uiDialogsZhaDeviceInfoUnknown
        }
        guard let date = BackupsInfo.date(from: text) ?? BackupsInfo.date(from: text + "Z") else {
            return text
        }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = locale
        return formatter.localizedString(for: date, relativeTo: now ?? Date())
    }

    private func signature(_ device: ZHADevice) -> String {
        guard let signature = device.signature,
              let data = try? JSONSerialization.data(
                  withJSONObject: signature.anyValue,
                  options: [.prettyPrinted, .sortedKeys]
              ) else {
            return ""
        }
        return String(data: data, encoding: .utf8) ?? ""
    }

    private func viewNetwork(_ device: ZHADevice) {
        pushed = ZHARoute.visualization(deviceId: device.deviceRegistryId).address
    }

    private func load() async {
        switch await host.integrations(.zha(.device(ieee: ieee))) {
        case let .success(value):
            if let device = ZHADevice(value: value) {
                state = .loaded(device)
            } else if state.value == nil {
                state = .failed(nil)
            }
        case let .failure(failure):
            // What is shown stays, as the frontend keeps it when a refresh fails.
            if state.value == nil {
                state = .failed(failure.message)
            }
        }
    }

    private func remove(_ device: ZHADevice) async {
        switch await host.integrations(.zha(.removeDevice(ieee: device.ieee))) {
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
        ZHADevicePage(host: host, ieee: DashboardZHAPreviewFixtures.plugIEEE)
    }
    .environmentObject(host.context)
}
