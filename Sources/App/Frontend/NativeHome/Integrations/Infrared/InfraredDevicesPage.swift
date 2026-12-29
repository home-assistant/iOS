import HADashboardPanelsKit
import Shared
import SwiftUI

/// The infrared devices (`infrared-devices-page`), which the frontend draws as a table: here a
/// list that can be searched, each device with what it does (the server's own words for an
/// emitter and a receiver) and when it was last used, leading to its page where it is a device of
/// the registry.
struct InfraredDevicesPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @Environment(\.dashboardPanelNow) private var now
    @Environment(\.locale) private var locale
    @ObservedObject private var host: Host
    @State private var search = ""

    init(host: Host) {
        self.host = host
    }

    var body: some View {
        let devices = InfraredDevice.devices(in: host.context)
            .filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) }
        IntegrationPageScroll {
            HAGroupedList {
                if devices.isEmpty {
                    HAGroupedListNote(FrontendStrings.uiPanelConfigInfraredNoDevices)
                }
                ForEach(devices) { device in
                    let facts =
                        "\(FrontendStrings.uiPanelConfigInfraredType): \(typeLabel(device.type)) · \(FrontendStrings.uiPanelConfigInfraredLastUsed): \(lastUsed(device))"
                    if let deviceId = device.deviceId {
                        IntegrationLinkRow(
                            path: "/config/devices/device/\(deviceId)",
                            headline: device.name,
                            supportingText: facts,
                            onUnavailable: { host.presentUnavailable(device.name) }
                        )
                    } else {
                        HAListItemButton(headline: device.name, supportingText: facts, endIcon: nil) {}
                            .disabled(true)
                    }
                }
            }
        }
        .searchable(text: $search, prompt: integrationsStrings.search)
        .navigationTitle(FrontendStrings.uiPanelConfigInfraredDevicesNavigation)
        .navigationBarTitleDisplayMode(.inline)
    }

    /// `component.infrared.entity_component.<class>.name`, as the server translates it.
    private func typeLabel(_ type: InfraredDeviceType) -> String {
        let words = host.context.presenter.wording.translations
        let emitter = words["component.infrared.entity_component.emitter.name"] ?? "Emitter"
        let receiver = words["component.infrared.entity_component.receiver.name"] ?? "Receiver"
        switch type {
        case .emitter: return emitter
        case .receiver: return receiver
        case .both: return "\(emitter), \(receiver)"
        }
    }

    private func lastUsed(_ device: InfraredDevice) -> String {
        guard let date = device.lastUsed else {
            return "—"
        }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = locale
        return formatter.localizedString(for: date, relativeTo: now ?? Date())
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        InfraredDevicesPage(host: host)
    }
    .environmentObject(host.context)
}
