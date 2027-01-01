import HADashboardUIKit
import SwiftUI

/// The settings of a network interface the Supervisor manages (a tab of `supervisor-network`):
/// for a wireless one the Wi-Fi network it is on, the networks it sees and how the one picked is
/// joined; for each IP version how it gets its addresses, the addresses, the gateway and the name
/// servers; Save, and "Reset configuration".
///
/// A change of the Wi-Fi network, an address or the gateway can cut the server off the network:
/// the frontend says so above Save once something was changed, and so does this.
struct DashboardNetworkInterfacePage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    private let original: SupervisorNetworkInterface
    private let onSaved: () async -> Void
    @State private var interface: SupervisorNetworkInterface
    @State private var isDirty = false
    @State private var isProcessing = false
    @State private var isScanning = false
    @State private var accessPoints: [SupervisorAccessPoint] = []
    @State private var notice: DashboardMachineNotice?
    /// Counts what replaces the fields' values from outside (a reset), to draw them again.
    @State private var revision = 0

    init(host: Host, interface: SupervisorNetworkInterface, onSaved: @escaping () async -> Void) {
        self.host = host
        self.original = interface
        self.onSaved = onSaved
        _interface = State(initialValue: interface)
    }

    private var strings: SystemPagesMachineStrings {
        pagesStrings.machine
    }

    var body: some View {
        HAInsetList {
            if interface.type == .wireless {
                wifiSection
            }
            if !interface.isWaitingForNetwork {
                ForEach(SupervisorIPVersion.allCases.filter { interface[$0] != nil }, id: \.self) { version in
                    DashboardNetworkIPSection(
                        version: version,
                        configuration: Binding(
                            get: { interface[version] ?? SupervisorIPConfiguration() },
                            set: { newValue in
                                interface[version] = newValue
                                isDirty = true
                            }
                        ),
                        revision: revision
                    )
                }
            }
            Section {
                if isDirty {
                    HAAlertView(strings.interfaceWarning, alertType: .warning)
                }
                Button {
                    Task {
                        await save()
                    }
                } label: {
                    HStack {
                        Text(strings.save)
                        if isProcessing {
                            Spacer()
                            ProgressView()
                        }
                    }
                }
                .disabled(!isDirty || isProcessing)
                .machineNotice($notice)
                Button(strings.interfaceReset, role: .destructive) {
                    reset()
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle(interface.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Wi-Fi

    private var wifiSection: some View {
        Section(strings.interfaceWifi) {
            if let ssid = interface.wifi?.ssid {
                Label {
                    Text(strings.interfaceConnectedTo(ssid))
                } icon: {
                    MaterialDesignIconsImage(icon: .wifiIcon, size: 24)
                }
            }
            Button {
                Task {
                    await scan()
                }
            } label: {
                HStack {
                    Label {
                        Text(strings.interfaceScan)
                    } icon: {
                        MaterialDesignIconsImage(icon: .wifiIcon, size: 24)
                    }
                    if isScanning {
                        Spacer()
                        ProgressView()
                    }
                }
            }
            .disabled(isScanning)
            ForEach(accessPoints) { accessPoint in
                Button {
                    interface.choose(accessPoint)
                    isDirty = true
                    revision += 1
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(accessPoint.ssid)
                                .haTextStyle(.primary)
                            Text("\(accessPoint.mac) - \(strings.interfaceSignalStrength): \(accessPoint.signal)")
                                .haFont(.footnote)
                                .haTextStyle(.secondary)
                        }
                        Spacer(minLength: 8)
                        if accessPoint.ssid == interface.chosenWifi?.ssid {
                            Image(systemSymbol: .checkmark)
                        }
                    }
                }
            }
            if let chosen = interface.chosenWifi {
                HARadioGroup(
                    label: nil,
                    options: SupervisorWifiAuth.offered.map { HAChoiceOption(id: $0, label: authName($0)) },
                    selection: Binding(
                        get: { chosen.auth == .unknown ? .open : chosen.auth },
                        set: { newValue in
                            interface.chosenWifi?.auth = newValue ?? .open
                            isDirty = true
                        }
                    )
                )
                if chosen.auth != .open {
                    HAInput(
                        label: strings.interfaceWifiPassword,
                        text: Binding(
                            get: { interface.chosenWifi?.psk ?? "" },
                            set: { newValue in
                                // An emptied field changes nothing, as the frontend's.
                                guard !newValue.isEmpty, interface.chosenWifi?.psk != newValue else {
                                    return
                                }
                                interface.chosenWifi?.psk = newValue
                                isDirty = true
                            }
                        ),
                        type: .password
                    )
                }
            }
        }
    }

    private func authName(_ auth: SupervisorWifiAuth) -> String {
        switch auth {
        case .open, .unknown: strings.interfaceAuthOpen
        case .wep: strings.interfaceAuthWEP
        case .wpaPSK: strings.interfaceAuthWPA
        case .sae: strings.interfaceAuthWPA3
        }
    }

    /// `GET /network/interface/<interface>/accesspoints`: the networks with a name, each once.
    private func scan() async {
        isScanning = true
        defer { isScanning = false }
        switch await host.systemPages(.scanAccessPoints(interface: interface.name)) {
        case let .success(value):
            accessPoints = SupervisorAccessPoint.networks(of: value)
        case let .failure(failure):
            notice = DashboardMachineNotice(title: strings.interfaceScanFailed, message: failure.message)
        }
    }

    // MARK: Saving

    /// "Reset configuration": the interface as the server has it, then addresses automatic, no
    /// name servers and no Wi-Fi network, to be saved.
    private func reset() {
        interface = original
        interface.reset()
        isDirty = true
        revision += 1
    }

    /// `POST /network/interface/<interface>/update`, then the interfaces again.
    private func save() async {
        isProcessing = true
        defer { isProcessing = false }
        switch await host.systemPages(.updateNetworkInterface(interface.name, options: interface.options)) {
        case .success:
            isDirty = false
            await onSaved()
            dismiss()
        case let .failure(failure):
            notice = DashboardMachineNotice(title: strings.interfaceFailedToChange, message: failure.message)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardNetworkInterfacePage(
            host: SystemPagesMachineFixtures.host(),
            interface: SupervisorNetworkInterface.interfaces(of: SystemPagesMachineFixtures.supervisorNetwork)[0],
            onSaved: {}
        )
    }
}
