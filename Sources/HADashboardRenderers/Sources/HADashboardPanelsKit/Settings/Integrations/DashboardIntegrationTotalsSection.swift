import HADashboardUIKit
import SwiftUI

/// How many devices, services and entities all of an integration's entries provide together, each
/// leading to their list (the "devices • entities" links of `ha-config-integration-page`).
struct DashboardIntegrationTotalsSection<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject var host: Host
    let domain: String
    let registries: ConfigRegistries

    var body: some View {
        let entryIds = registries.entryIds(of: domain)
        let provided = registries.devices.filter { device in
            device.disabledBy == nil && device.configEntries.contains(where: entryIds.contains)
        }
        let services = provided.filter(\.isService).count
        let devices = provided.count - services
        let entities = registries.entities.filter { $0.configEntryId.map(entryIds.contains) ?? false }.count
        if !provided.isEmpty || entities > 0 {
            Section {
                if !provided.isEmpty {
                    NavigationLink {
                        DashboardDevicesPage(host: host, integration: domain)
                            .modifier(host.surroundings())
                    } label: {
                        Label(
                            [
                                devices > 0 ? strings.config.countDevices(devices) : nil,
                                services > 0 ? strings.config.countServices(services) : nil,
                            ].compactMap { $0 }.joined(separator: " • "),
                            systemSymbol: .squareStack3dUp
                        )
                    }
                }
                if entities > 0 {
                    NavigationLink {
                        DashboardEntitiesPage(host: host, integration: domain)
                            .modifier(host.surroundings())
                    } label: {
                        Label(strings.config.countEntities(entities), systemSymbol: .listBullet)
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardIntegrationTotalsSection(
                host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                domain: "hue",
                registries: ConfigRegistries(
                    devices: [ConfigDevice(id: "lamp", name: "Lamp", configEntries: ["hue"])],
                    configEntries: [ConfigEntry(entryId: "hue", domain: "hue", title: "Hue")]
                )
            )
        }
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
