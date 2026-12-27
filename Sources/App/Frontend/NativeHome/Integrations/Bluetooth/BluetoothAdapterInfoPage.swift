import HADashboardPanelsKit
import SwiftUI

/// The Bluetooth adapters (`bluetooth-adapter-info-page`), under the system's bar: each adapter
/// and proxy with where it is, how it scans and how many of its connection slots are in use, a
/// button to its options (a proxy's are those of the integration that provides it) and the way to
/// its connections; a warning under one that scans in another mode than it was asked to; the
/// disabled adapters with a button to enable them; and the way to the integration's page.
struct BluetoothAdapterInfoPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var allStrings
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

    private var strings: DashboardBluetoothStrings {
        allStrings.bluetooth
    }

    var body: some View {
        let adapters = model.adapters ?? BluetoothAdapters()
        IntegrationPageScroll {
            HAGroupedList {
                if adapters.enabled.isEmpty {
                    HAListItemText(headline: strings.noScannerStateAvailable)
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
                        supportingText: [areaName(adapter.device.areaId), strings.disabledByUser]
                            .compactMap { $0 }.joined(separator: " · "),
                        enable: strings.enable,
                        onEnable: { enable(adapter.entry) }
                    )
                }
                ForEach(adapters.disabledEntriesWithoutDevice) { entry in
                    BluetoothDisabledAdapterRow(
                        headline: entry.title,
                        supportingText: strings.disabledByUser,
                        enable: strings.enable,
                        onEnable: { enable(entry) }
                    )
                }
            }
            Button(strings.manageIntegration) {
                host.context.perform(.navigate(path: Self.integrationPath))
            }
            .buttonStyle(.haCompact(appearance: .plain))
        }
        .navigationTitle(strings.adapterInfoTitle)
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
            onUnavailable: { host.presentUnavailable(strings.connections) }
        )
        if let state, state.isMismatch, details != nil {
            mismatchWarning(name: adapter.name, state: state, type: type)
        }
    }

    private func optionsLabel(isRemote: Bool, entry: ConfigEntry?) -> String {
        guard isRemote, let entry else {
            return strings.optionFlow
        }
        return strings.sourceOptionFlow(host.context.presenter.integrationName(entry.domain))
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
            instructions.append(strings.scannerModeMismatchRemote)
        }
        if type == .usb || type == .unknown {
            instructions.append(strings.scannerModeMismatchUSB)
        }
        if type == .uart || type == .unknown {
            instructions.append(strings.scannerModeMismatchUART)
        }
        return HAAlertView(alertType: .warning) {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                Text(strings.scannerModeMismatch(name, mode(state.requestedMode), mode(state.currentMode)))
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
        case nil: strings.scanningModeNone
        case .active: strings.scanningModeActive
        case .passive: strings.scanningModePassive
        case .auto, .unknown: mode?.rawValue ?? ""
        }
    }

    /// `_formatModeLabel`
    private func modeLabel(_ mode: BluetoothScannerMode?) -> String {
        switch mode {
        case nil: strings.scanningModeNoneLabel
        case .active: strings.scanningModeActiveLabel
        case .passive: strings.scanningModePassiveLabel
        case .auto, .unknown: mode?.rawValue ?? ""
        }
    }

    /// `_formatScannerModeText`
    private func modeText(_ state: BluetoothScannerState?) -> String {
        guard let state else {
            return strings.scannerStateUnknown
        }
        if state.requestedMode == .auto {
            return strings.scanningModeAutoWithCurrent(mode(state.currentMode))
        }
        return modeLabel(state.currentMode)
    }

    private func connectionText(_ allocation: BluetoothAllocation?) -> String {
        guard let allocation else {
            return strings.noConnectionSlotAllocations
        }
        guard allocation.slots > 0 else {
            return strings.noConnectionSlots
        }
        return "\(allocation.used)/\(allocation.slots) \(strings.activeConnections)"
    }

    private func loadEntries() async {
        await model.loadEntries(domain: nil, on: host, unknownError: strings.unknownError)
    }

    /// `_handleEnable`: enables the entry, says when a restart is needed, and reads the entries
    /// again.
    private func enable(_ entry: ConfigEntry) {
        Task {
            switch await host.integrations(.bluetooth(.enableConfigEntry(entryId: entry.entryId))) {
            case let .success(result):
                if result["require_restart"]?.boolValue == true {
                    notice = BluetoothNotice(text: strings.enableRestartConfirm)
                }
                await loadEntries()
            case let .failure(error):
                notice = BluetoothNotice(title: strings.enableError, text: error.message ?? strings.unknownError)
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
