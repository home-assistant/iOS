import HADashboardPanelsKit
import Shared
import SwiftUI

/// The Bluetooth adapters (`bluetooth-adapter-info-page`), under the system's bar: each adapter
/// and proxy with where it is, how it scans and how many of its connection slots are in use, a
/// button to its options (a proxy's are those of the integration that provides it) and the way to
/// its connections; a warning under one that scans in another mode than it was asked to; the
/// disabled adapters with a button to enable them; and the way to the integration's page.
struct BluetoothAdapterInfoPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @StateObject private var model = BluetoothPanelModel()
    @State private var optionsFlow: DataEntryFlowStart?
    @State private var notice: BluetoothNotice?

    /// `/config/integrations/integration/bluetooth`: the integration's own page.
    static var integrationPath: String { "/config/integrations/integration/bluetooth" }

    init(host: Host) {
        self.host = host
    }

    var body: some View {
        let adapters = model.adapters ?? BluetoothAdapters()
        IntegrationPageScroll {
            HAGroupedList {
                if adapters.enabled.isEmpty {
                    HAListItemText(headline: FrontendStrings.uiPanelConfigBluetoothNoScannerStateAvailable)
                        .padding(DesignSystem.Spaces.oneAndHalf)
                        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                        .haThemedText()
                        .background(Color.haCardBackground)
                }
                ForEach(adapters.enabled) { adapter in
                    enabledRow(adapter)
                }
                ForEach(adapters.disabled) { adapter in
                    BluetoothDisabledAdapterRow(
                        headline: adapter.name,
                        supportingText: [
                            areaName(adapter.device.areaId),
                            FrontendStrings.uiPanelConfigBluetoothDisabledByUser,
                        ]
                        .compactMap { $0 }.joined(separator: " · "),
                        enable: FrontendStrings.uiCommonEnable,
                        onEnable: { enable(adapter.entry) }
                    )
                }
                ForEach(adapters.disabledEntriesWithoutDevice) { entry in
                    BluetoothDisabledAdapterRow(
                        headline: entry.title,
                        supportingText: FrontendStrings.uiPanelConfigBluetoothDisabledByUser,
                        enable: FrontendStrings.uiCommonEnable,
                        onEnable: { enable(entry) }
                    )
                }
            }
            Button(FrontendStrings.uiPanelConfigBluetoothManageIntegration) {
                host.context.perform(.navigate(path: Self.integrationPath))
            }
            .buttonStyle(.haCompact(appearance: .plain))
        }
        .navigationTitle(FrontendStrings.uiPanelConfigBluetoothAdapterInfoTitle)
        .navigationBarTitleDisplayMode(.inline)
        .dashboardDataEntryFlow(host: host, start: $optionsFlow)
        .alert(
            notice?.title ?? "",
            isPresented: Binding(get: { notice != nil }, set: {
                if !$0 {
                    notice = nil
                }
            }),
            presenting: notice
        ) { _ in
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: { notice in
            Text(notice.text)
        }
        .task {
            await loadEntries()
        }
        .task {
            await model.loadDevices(on: host)
        }
        .task {
            await model.followAllocations(on: host)
        }
        .task {
            await model.followScannerStates(on: host)
        }
        .task {
            await model.followScanners(on: host)
        }
    }

    private func areaName(_ areaId: String?) -> String? {
        host.context.hass.area(areaId)?.name
    }

    @ViewBuilder
    private func enabledRow(_ adapter: BluetoothAdapter) -> some View {
        let details = adapter.address.flatMap { model.scanners[$0] }
        let state = details.flatMap { model.scannerStates[$0.source] }
        let type = details?.type ?? .unknown
        let isRemote = type == .remote
        // Remote scanners are configured through the integration providing them.
        let optionsEntry = isRemote ? sourceEntry(of: adapter.device) : adapter.entry
        let canConfigure = optionsEntry.map { !isRemote || ($0.supportsOptions && !$0.isDisabled) } ?? false
        let allocation = details.flatMap { model.allocations[$0.source] }
        BluetoothAdapterRow(
            headline: adapter.name,
            supportingText: [areaName(adapter.device.areaId), modeText(state), connectionText(allocation)]
                .compactMap { $0 }.joined(separator: " · "),
            path: BluetoothRoute.connectionMonitor(source: adapter.address).address,
            optionsLabel: canConfigure ? optionsLabel(isRemote: isRemote, entry: optionsEntry) : nil,
            onOptions: {
                if let optionsEntry {
                    optionsFlow = .options(entryId: optionsEntry.entryId, domain: optionsEntry.domain)
                }
            },
            onUnavailable: { host.presentUnavailable(FrontendStrings.uiPanelConfigBluetoothNavigationConnections) }
        )
        if let state, state.isMismatch, details != nil {
            mismatchWarning(name: adapter.name, state: state, type: type)
        }
    }

    private func optionsLabel(isRemote: Bool, entry: ConfigEntry?) -> String {
        guard isRemote, let entry else {
            return FrontendStrings.uiPanelConfigBluetoothOptionFlow
        }
        return FrontendStrings.format(
            FrontendStrings.uiPanelConfigBluetoothSourceOptionFlow,
            ["integration": host.context.presenter.integrationName(entry.domain)]
        )
    }

    /// `_getSourceConfigEntry`: the Bluetooth integration makes its own device for a remote
    /// scanner, linked through `via_device_id` to the device of the integration that provides it,
    /// where that integration's config entry is looked for.
    private func sourceEntry(of device: ConfigDevice) -> ConfigEntry? {
        guard let source = device.viaDeviceId.flatMap({ id in model.devices?.first { $0.id == id } }) else {
            return nil
        }
        let others = (model.entries ?? []).filter { $0.domain != "bluetooth" }
        if let primary = source.primaryConfigEntry, let entry = others.first(where: { $0.entryId == primary }) {
            return entry
        }
        return source.configEntries.lazy.compactMap { id in others.first { $0.entryId == id } }.first
    }

    private func mismatchWarning(
        name: String,
        state: BluetoothScannerState,
        type: BluetoothScannerType
    ) -> some View {
        var instructions: [String] = []
        if type == .remote || type == .unknown {
            instructions.append(FrontendStrings.uiPanelConfigBluetoothScannerModeMismatchRemote)
        }
        if type == .usb || type == .unknown {
            instructions.append(FrontendStrings.uiPanelConfigBluetoothScannerModeMismatchUsb)
        }
        if type == .uart || type == .unknown {
            instructions.append(FrontendStrings.uiPanelConfigBluetoothScannerModeMismatchUart)
        }
        return HAAlertView(alertType: .warning) {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                Text(FrontendStrings.format(
                    FrontendStrings.uiPanelConfigBluetoothScannerModeMismatch,
                    ["name": name, "requested": mode(state.requestedMode), "current": mode(state.currentMode)]
                ))
                ForEach(instructions, id: \.self) { instruction in
                    Text("• \(instruction)")
                }
            }
        }
        .padding(DesignSystem.Spaces.one)
        .haThemedText()
        .background(Color.haCardBackground)
    }

    /// `_formatMode`
    private func mode(_ mode: BluetoothScannerMode?) -> String {
        switch mode {
        case nil: FrontendStrings.uiPanelConfigBluetoothScanningModeNone
        case .active: FrontendStrings.uiPanelConfigBluetoothScanningModeActive
        case .passive: FrontendStrings.uiPanelConfigBluetoothScanningModePassive
        case .auto, .unknown: mode?.rawValue ?? ""
        }
    }

    /// `_formatModeLabel`
    private func modeLabel(_ mode: BluetoothScannerMode?) -> String {
        switch mode {
        case nil: FrontendStrings.uiPanelConfigBluetoothScanningModeNoneLabel
        case .active: FrontendStrings.uiPanelConfigBluetoothScanningModeActiveLabel
        case .passive: FrontendStrings.uiPanelConfigBluetoothScanningModePassiveLabel
        case .auto, .unknown: mode?.rawValue ?? ""
        }
    }

    /// `_formatScannerModeText`
    private func modeText(_ state: BluetoothScannerState?) -> String {
        guard let state else {
            return FrontendStrings.uiPanelConfigBluetoothScannerStateUnknown
        }
        if state.requestedMode == .auto {
            return FrontendStrings.format(
                FrontendStrings.uiPanelConfigBluetoothScanningModeAutoWithCurrent,
                ["current": mode(state.currentMode)]
            )
        }
        return modeLabel(state.currentMode)
    }

    private func connectionText(_ allocation: BluetoothAllocation?) -> String {
        guard let allocation else {
            return FrontendStrings.uiPanelConfigBluetoothNoConnectionSlotAllocations
        }
        guard allocation.slots > 0 else {
            return FrontendStrings.uiPanelConfigBluetoothNoConnectionSlots
        }
        return "\(allocation.used)/\(allocation.slots) \(FrontendStrings.uiPanelConfigBluetoothActiveConnections)"
    }

    private func loadEntries() async {
        await model.loadEntries(domain: nil, on: host, unknownError: FrontendStrings.uiCommonUnknownError)
    }

    /// `_handleEnable`: enables the entry, says when a restart is needed, and reads the entries
    /// again.
    private func enable(_ entry: ConfigEntry) {
        Task {
            switch await host.integrations(.bluetooth(.enableConfigEntry(entryId: entry.entryId))) {
            case let .success(result):
                if result["require_restart"]?.boolValue == true {
                    notice = BluetoothNotice(
                        text: FrontendStrings
                            .uiPanelConfigIntegrationsConfigEntryEnableRestartConfirm
                    )
                }
                await loadEntries()
            case let .failure(error):
                notice = BluetoothNotice(
                    title: FrontendStrings.uiPanelConfigIntegrationsConfigEntryDisableError,
                    text: error.message ?? FrontendStrings.uiCommonUnknownError
                )
            }
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    host.integrationsServer.bluetooth.hasModeMismatch = true
    return NavigationStack {
        BluetoothAdapterInfoPage(host: host)
    }
    .integrationsDestination(host: host)
}
