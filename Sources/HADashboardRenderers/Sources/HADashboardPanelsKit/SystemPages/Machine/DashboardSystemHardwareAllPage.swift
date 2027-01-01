import HADashboardUIKit
import SwiftUI

/// Every device the Supervisor sees attached (`ha-config-hardware-all`), under the system's bar:
/// searchable by name, path, id or attribute as the frontend's table is, each pushing its details.
public struct DashboardSystemHardwareAllPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<[HardwareDevice]>.loading
    @State private var search = ""

    public init(host: Host) {
        self.host = host
    }

    private var strings: SystemPagesMachineStrings {
        pagesStrings.machine
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(devices):
                HAInsetList {
                    ForEach(filtered(devices)) { device in
                        NavigationLink {
                            DashboardHardwareDeviceView(device: device)
                                .modifier(host.surroundings())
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
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message ?? strings.hardwareFailedToGet))
            }
        }
        .navigationTitle(strings.hardwareSystemHardware)
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $search, prompt: strings.hardwareSearch)
        .task {
            switch await host.systemPages(.supervisorHardware) {
            case let .success(value):
                state = .loaded(HardwareInfo(hardware: nil, operatingSystem: nil, supervisorDevices: value).devices)
            case let .failure(error):
                state = .failed(error.message)
            }
        }
    }

    /// The frontend's filter: every word somewhere in a device's name, path, id or attributes.
    private func filtered(_ devices: [HardwareDevice]) -> [HardwareDevice] {
        let words = search.lowercased().split(separator: " ")
        guard !words.isEmpty else {
            return devices
        }
        return devices.filter { device in
            let text = (
                [device.name, device.devicePath, device.subsystem] + device.links
                    + device.attributes.map { "\($0.key) \($0.value)" }
            ).joined(separator: " ").lowercased()
            return words.allSatisfy { text.contains($0) }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardSystemHardwareAllPage(host: SystemPagesMachineFixtures.host())
    }
}
