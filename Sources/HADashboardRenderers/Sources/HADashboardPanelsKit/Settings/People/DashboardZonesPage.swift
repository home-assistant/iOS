import HADashboardUIKit
import SwiftUI

/// The zones page of Home Assistant's settings (`ha-config-zone`), drawn the way the app's
/// settings are: Home Assistant's own location, the zones set up in the interface with their
/// radius, and those of YAML, which it cannot change. Adding and changing zones is the zone
/// dialog's work, which has no native version; the zones' map is the map page's.
public struct DashboardZonesPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        DashboardConfigListPage(
            host: host,
            title: strings.config.zonesTitle,
            request: .zones,
            read: ConfigZone.list(from:)
        ) { zones in
            let stored = Set(zones.map { "zone.\($0.id)" })
            let yaml = context.hass.entityIds
                .filter { Domain(entityId: $0) == .zone && $0 != "zone.home" && !stored.contains($0) }
            Section {
                if let home = context.states.entity("zone.home") {
                    DashboardConfigRow(
                        title: context.presenter.name(entityId: home.entityId, entity: home),
                        lines: [strings.config.zonesHome]
                    ) {
                        DashboardConfigIcon(icon: .homeIcon)
                    }
                }
            }
            Section {
                if zones.isEmpty {
                    DashboardConfigEmptyRow(text: strings.config.zonesNone)
                }
                ForEach(zones) { zone in
                    DashboardConfigRow(
                        title: zone.name,
                        lines: [zone.radius.map { radius in
                            Measurement(value: radius, unit: UnitLength.meters)
                                .formatted(.measurement(width: .abbreviated, usage: .asProvided))
                        }].compactMap { $0 },
                        isDimmed: zone.isPassive
                    ) {
                        DashboardConfigIcon(named: zone.icon, fallback: .mapMarkerRadiusIcon)
                    }
                }
            }
            if !yaml.isEmpty {
                Section {
                    ForEach(yaml, id: \.self) { entityId in
                        let entity = context.states.entity(entityId)
                        DashboardConfigRow(title: context.entityName(entityId)) {
                            DashboardConfigIcon(icon: context.presenter.icon(entityId: entityId, entity: entity))
                        }
                    }
                } footer: {
                    Text(strings.config.zonesConfiguredInYAML)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardZonesPage(host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
