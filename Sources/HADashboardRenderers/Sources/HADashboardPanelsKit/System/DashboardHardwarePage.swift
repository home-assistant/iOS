import HADashboardUIKit
import SwiftUI

/// The hardware page of Home Assistant's settings (`ha-config-hardware-overview` and
/// `ha-config-hardware-all`), drawn the way the app's settings are: the board the server runs on
/// with its documentation, the radios and sticks plugged into it, and on a server that runs a
/// Supervisor, every device it sees, searchable, each pushing its details.
public struct DashboardHardwarePage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<HardwareInfo>.loading

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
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
        .task {
            await load()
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
            }
            if !hardware.dongles.isEmpty {
                Section {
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
                }
            }
            if !hardware.devices.isEmpty {
                Section(strings.hardwareSystemHardware) {
                    ForEach(hardware.devices) { device in
                        NavigationLink {
                            DashboardHardwareDeviceView(device: device)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(device.name)
                                Text(device.devicePath)
                                    .haFont(.footnote)
                                    .haTextStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .refreshable {
            await load()
        }
    }

    private func load() async {
        let hasSupervisor = host.context.hass.components.contains("hassio") || host.context.hass.components.isEmpty
        let answer = await host.system(.hardware)
        let hardware = try? answer.get()
        let operatingSystem = hasSupervisor ? try? await host.system(.supervisor(.operatingSystem)).get() : nil
        let devices = hasSupervisor ? try? await host.system(.supervisor(.hardware)).get() : nil
        // Either of them has something to show; with none, there is only what went wrong.
        if case let .failure(error) = answer, operatingSystem == nil, devices == nil {
            state = .failed(error.message)
            return
        }
        state = .loaded(HardwareInfo(hardware: hardware, operatingSystem: operatingSystem, supervisorDevices: devices))
    }
}

#Preview {
    NavigationStack {
        DashboardHardwarePage(host: DashboardPanelsPreviewHost())
    }
}
