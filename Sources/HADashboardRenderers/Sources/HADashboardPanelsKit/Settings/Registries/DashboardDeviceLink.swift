import HADashboardUIKit
import SwiftUI

/// A device as the settings' pages list it beside an area or another device: its integration's
/// icon, its name, and its make and model, or what the page says about it instead. It pushes the
/// device's page.
struct DashboardDeviceLink<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject var host: Host
    let device: ConfigDevice
    let registries: ConfigRegistries
    /// What to say under the name instead of the make and model.
    var details: [String]?

    var body: some View {
        NavigationLink {
            RegistriesDestinationOr(address: RegistriesRoute.device(deviceId: device.id).address) {
                DashboardDevicePage(host: host, deviceId: device.id)
            }
            .modifier(host.surroundings())
        } label: {
            DashboardConfigRow(
                title: device.displayName ?? strings.config.unnamedDevice,
                lines: [
                    details?.joined(separator: " • ")
                        ?? [device.manufacturer, device.modelName].compactMap { $0 }.joined(separator: " "),
                ].filter { !$0.isEmpty },
                isDimmed: device.disabledBy != nil
            ) {
                if let domain = registries.domains(of: device).first {
                    DashboardIntegrationIcon(domain: domain)
                } else {
                    DashboardConfigIcon(icon: .devicesIcon)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardDeviceLink(
                host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                device: ConfigDevice(id: "remote", name: "Remote", manufacturer: "IKEA of Sweden"),
                registries: ConfigRegistries()
            )
        }
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
