import HADashboardUIKit
import SwiftUI

/// One entry of an integration's page (`ha-config-entry-row`): its title and state, what went
/// wrong, the devices it provides and its entities.
struct DashboardConfigEntrySection<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dashboardIntegrationElements) private var elements
    @Environment(\.dashboardConfigDestination) private var destination
    @ObservedObject var host: Host
    let entry: ConfigEntry
    let registries: ConfigRegistries
    @State private var flow: DataEntryFlowStart?

    private var stateColor: Color? {
        switch entry.state {
        case .setupError, .setupRetry, .migrationError: .haErrorColor
        case .notLoaded, .failedUnload: .haWarningColor
        default: nil
        }
    }

    var body: some View {
        let devices = registries.devices
            .filter { $0.configEntries.contains(entry.entryId) }
            .sorted {
                ($0.displayName ?? "").localizedStandardCompare($1.displayName ?? "") == .orderedAscending
            }
        let entities = registries.entities.filter { $0.configEntryId == entry.entryId }
        Section {
            if entry.isDisabled || entry.state != .loaded {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(
                            entry.isDisabled ? strings.config.integrationsDisabled : strings.config
                                .entryState(entry.state)
                        )
                        if let reason = entry.reason {
                            Text(reason)
                                .haFont(.subheadline)
                                .haTextStyle(.secondary)
                        }
                    }
                } icon: {
                    Image(systemSymbol: .exclamationmarkCircleFill)
                        .haTextStyle(.secondary, unless: stateColor)
                }
            }
            if let panel = elements.entryPanelAddress(entry) {
                // An integration with a panel of its own is configured there, not in the entry's options.
                if let page = destination(panel) {
                    NavigationLink {
                        page
                    } label: {
                        Label(strings.flow.configure, systemSymbol: .gearshape)
                    }
                } else {
                    Button {
                        host.presentUnavailable(strings.flow.configure)
                    } label: {
                        Label(strings.flow.configure, systemSymbol: .gearshape)
                    }
                }
            } else if entry.supportsOptions, !entry.isDisabled, entry.state == .loaded {
                Button {
                    flow = .options(entryId: entry.entryId, domain: entry.domain)
                } label: {
                    Label(strings.flow.configure, systemSymbol: .gearshape)
                }
                .dashboardDataEntryFlow(host: host, start: $flow)
            }
            if entry.source == "yaml" {
                Text(strings.config.integrationYAMLEntry)
                    .haFont(.subheadline)
                    .haTextStyle(.secondary)
            }
            ForEach(devices) { device in
                DashboardDeviceLink(
                    host: host,
                    device: device,
                    registries: registries,
                    details: details(of: device, entities: entities)
                )
            }
            if !entities.isEmpty {
                NavigationLink {
                    DashboardEntitiesPage(host: host, configEntryId: entry.entryId)
                        .modifier(host.surroundings())
                } label: {
                    Label(strings.config.countEntities(entities.count), systemSymbol: .listBullet)
                }
            }
        } header: {
            Text(entry.title)
        }
    }

    /// The device's area, what it is, and how many of the entry's entities it has
    /// (`ha-config-entry-device-row`).
    private func details(of device: ConfigDevice, entities: [ConfigEntity]) -> [String] {
        let count = entities.filter { $0.deviceId == device.id }.count
        return [
            host.context.hass.area(device.areaId)?.name,
            device.modelName ?? device.swVersion ?? device.manufacturer,
            count > 0 ? strings.config.countEntities(count) : nil,
        ].compactMap { $0 }
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardConfigEntrySection(
                host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                entry: ConfigEntry(entryId: "shelly", domain: "shelly", title: "Coffee plug", state: .setupRetry),
                registries: ConfigRegistries()
            )
        }
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
