import HADashboardPanelsKit
import Shared
import SwiftUI

/// The Bluetooth network's map (`bluetooth-network-visualization`) as a list, under the system's
/// bar: what the frontend draws as a graph around Home Assistant is listed by the graph's own
/// categories. The scanners with their area; then, under each scanner, the devices it hears, those
/// the registry knows first and the unknown ones after, each with its address and RSSI. A device
/// the registry knows leads to its page, as a click on its node does. The system's search filters
/// by name, address, manufacturer and model, as the graph's does.
struct BluetoothVisualizationPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var allStrings
    @ObservedObject private var host: Host
    @StateObject private var model = BluetoothPanelModel()
    @State private var search = ""

    init(host: Host) {
        self.host = host
    }

    private func areaName(of device: ConfigDevice?) -> String? {
        host.context.hass.area(device?.areaId)?.name
    }

    /// `_getBluetoothDeviceName`
    private func name(of address: String) -> String {
        if let name = model.deviceName(of: address) {
            return name
        }
        if let scanner = model.scanners[address] {
            return scanner.name.isEmpty ? address : scanner.name
        }
        return model.advertisements[address].map(\.name).flatMap { $0.isEmpty ? nil : $0 } ?? address
    }

    private func matches(_ address: String) -> Bool {
        let text = search.trimmingCharacters(in: .whitespaces).lowercased()
        guard !text.isEmpty else {
            return true
        }
        let device = model.devicesByAddress[address]
        return [name(of: address), address, device?.manufacturer ?? "", device?.model ?? ""]
            .contains { $0.lowercased().contains(text) }
    }

    /// The advertisements that are not a scanner's own (proxies sometimes appear as end devices
    /// too), known to the registry or not.
    private func devices(known: Bool) -> [BluetoothAdvertisement] {
        model.advertisements.list
            .filter { model.scanners[$0.address] == nil && (model.devicesByAddress[$0.address] != nil) == known }
            .filter { matches($0.address) }
            .sorted { $0.rssi > $1.rssi }
    }

    var body: some View {
        let scanners = model.scanners.sorted.filter { matches($0.source) }
        let known = devices(known: true)
        let unknown = devices(known: false)
        IntegrationPageScroll {
            HAGroupedList {
                HAListItemButton(
                    headline: FrontendStrings.uiPanelConfigAppsDashboardCapabilityLabelCore,
                    icon: .homeAssistantIcon,
                    endIcon: nil
                ) {}
                    .allowsHitTesting(false)
            }
            if !scanners.isEmpty {
                HAGroupedList(header: FrontendStrings.uiPanelConfigBluetoothScanners) {
                    ForEach(scanners, id: \.source) { scanner in
                        deviceRow(
                            address: scanner.source,
                            supportingText: [areaName(of: model.devicesByAddress[scanner.source]), scanner.source]
                                .compactMap { $0 }.joined(separator: " · ")
                        )
                    }
                }
            }
            if !known.isEmpty {
                HAGroupedList(header: FrontendStrings.uiPanelConfigBluetoothKnownDevices) {
                    ForEach(known) { advertisement in
                        deviceRow(address: advertisement.address, supportingText: details(advertisement))
                    }
                }
            }
            if !unknown.isEmpty {
                HAGroupedList(header: FrontendStrings.uiPanelConfigBluetoothUnknownDevices) {
                    ForEach(unknown) { advertisement in
                        deviceRow(address: advertisement.address, supportingText: details(advertisement))
                    }
                }
            }
        }
        .searchable(text: $search, prompt: allStrings.search)
        .navigationTitle(FrontendStrings.uiPanelConfigBluetoothNavigationVisualization)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await model.loadDevices(on: host)
        }
        .task {
            await model.followScanners(on: host)
        }
        .task {
            await model.followAdvertisements(on: host)
        }
    }

    /// What the graph's tooltip says of a device: its address, its RSSI, the scanner that hears
    /// it, and its area.
    private func details(_ advertisement: BluetoothAdvertisement) -> String {
        [
            advertisement.address,
            "\(FrontendStrings.uiPanelConfigBluetoothRssi): \(advertisement.rssi)",
            "\(FrontendStrings.uiPanelConfigBluetoothSource): \(name(of: advertisement.source))",
            areaName(of: model.devicesByAddress[advertisement.address])
                .map { "\(FrontendStrings.uiComponentsAreaPickerArea): \($0)" },
        ].compactMap { $0 }.joined(separator: " · ")
    }

    @ViewBuilder
    private func deviceRow(address: String, supportingText: String) -> some View {
        if let device = model.devicesByAddress[address] {
            IntegrationLinkRow(
                path: "/config/devices/device/\(device.id)",
                headline: name(of: address),
                supportingText: supportingText,
                onUnavailable: { host.presentUnavailable(name(of: address)) }
            )
        } else {
            HAListItemText(headline: name(of: address), supportingText: supportingText)
                .padding(DesignSystem.Spaces.oneAndHalf)
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .haThemedText()
                .background(Color.haCardBackground)
        }
    }
}

#Preview {
    NavigationStack {
        BluetoothVisualizationPage(host: DashboardIntegrationsPreviewFixtures.host())
    }
}
