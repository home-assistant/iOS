import HADashboardUIKit
import SwiftUI

/// The hardware page of Home Assistant's settings (`ha-config-hardware-overview`), under the
/// system's bar: the board the server runs on with its documentation, the radios plugged into
/// it, the way to every device the Supervisor sees, how busy the processor and the memory are,
/// charted as the readings come, and on a server with a Supervisor the bar's button to the
/// restart dialog, where rebooting and shutting down the host are asked for.
public struct DashboardSystemHardwarePage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<HardwareInfo>.loading
    @State private var history = SystemStatusHistory()
    @State private var isShowingRestartDialog = false
    /// The integrations loaded, which say whether there is a Supervisor and readings to chart.
    @State private var components: Set<String> = []

    public init(host: Host) {
        self.host = host
    }

    private var strings: SystemPagesMachineStrings {
        pagesStrings.machine
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(hardware):
                list(hardware)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.hardwareTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            if components.contains("hassio") {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingRestartDialog = true
                    } label: {
                        Label(strings.hardwareRestart, systemSymbol: .power)
                    }
                }
            }
        }
        .dashboardRestartDialog(host: host, isPresented: $isShowingRestartDialog)
        .task {
            await load()
            for await message in host.systemPagesEvents(.systemStatus) {
                if let status = SystemStatus(value: message) {
                    history.append(status)
                }
            }
        }
    }

    private func list(_ hardware: HardwareInfo) -> some View {
        HAInsetList {
            Section {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(hardware.boardName ?? strings.hardwareGeneric)
                        if let boardId = hardware.boardId {
                            Text(boardId)
                                .haFont(.footnote)
                                .haTextStyle(.secondary)
                        }
                    }
                } icon: {
                    MaterialDesignIconsImage(icon: .memoryIcon, size: 24)
                }
                if let url = hardware.documentationURL {
                    Link(destination: url) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(strings.hardwareDocumentation)
                                    .haTextStyle(.primary)
                                Text(strings.hardwareDocumentationDescription)
                                    .haFont(.footnote)
                                    .haTextStyle(.secondary)
                            }
                            Spacer(minLength: 8)
                            Image(systemSymbol: .arrowUpRight)
                                .font(.footnote.weight(.semibold))
                                .haTextStyle(.tertiary)
                        }
                    }
                }
                ForEach(hardware.dongles) { dongle in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(dongle.name)
                        let detail = [dongle.manufacturer, dongle.description].compactMap { $0 }
                        if !detail.isEmpty {
                            Text(detail.joined(separator: " "))
                                .haFont(.footnote)
                                .haTextStyle(.secondary)
                        }
                    }
                }
                if !hardware.devices.isEmpty {
                    NavigationLink(strings.hardwareSystemHardware) {
                        DashboardSystemHardwareAllPage(host: host)
                            .modifier(host.surroundings())
                    }
                }
            }
            if components.contains("hardware") {
                status
            }
        }
        .refreshable {
            await load()
        }
    }

    /// The two cards of the frontend: each with its newest reading and the readings before it.
    @ViewBuilder
    private var status: some View {
        if let latest = history.latest {
            Section {
                reading(
                    strings.hardwareProcessor,
                    value: "\(latest.cpuPercent.formatted(.number.precision(.fractionLength(0)).locale(locale)))%",
                    share: \.cpuPercent
                )
            }
            Section {
                reading(
                    strings.hardwareMemory,
                    value: "\(gigabytes(latest.memoryUsedGB)) GB / \(gigabytes(latest.memoryTotalGB)) GB",
                    share: \.memoryUsedPercent
                )
            }
        } else {
            Section {
                Text(strings.hardwareLoadingSystemData)
                    .haTextStyle(.secondary)
            }
        }
    }

    /// One decimal, as the frontend's `toFixed(1)`.
    private func gigabytes(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(1)).locale(locale))
    }

    private func reading(_ title: String, value: String, share: KeyPath<SystemStatus, Double>) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            HStack {
                Text(title)
                Spacer(minLength: 8)
                Text(value)
                    .haTextStyle(.secondary)
            }
            DashboardSystemStatusChart(samples: history.samples, share: share, presenter: host.context.presenter)
                .accessibilityLabel(title)
                .accessibilityValue(value)
        }
        .padding(.vertical, 4)
    }

    /// `_load`: the hardware integrations' board, and with a Supervisor the system it runs and
    /// the devices it sees.
    private func load() async {
        components = await SystemPagesComponents.load(host)
        let hasSupervisor = components.contains("hassio")
        let hardware = try? await host.systemPages(.hardwareInfo).get()
        let operatingSystem = hasSupervisor ? try? await host.systemPages(.operatingSystemInfo).get() : nil
        let devices = hasSupervisor ? try? await host.systemPages(.supervisorHardware).get() : nil
        state = .loaded(HardwareInfo(hardware: hardware, operatingSystem: operatingSystem, supervisorDevices: devices))
    }
}

#Preview {
    NavigationStack {
        DashboardSystemHardwarePage(host: SystemPagesMachineFixtures.host())
    }
}
