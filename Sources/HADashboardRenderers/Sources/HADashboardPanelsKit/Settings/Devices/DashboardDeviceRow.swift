import HADashboardUIKit
import SwiftUI

/// A row of the devices table, as a phone shows it: the integration's icon, the device's name,
/// what it is part of, who made it, where it is and what provides it, and its battery.
struct DashboardDeviceRow: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    let row: DevicesTableRow

    private var lines: [String] {
        [
            row.parentDeviceName.map(strings.config.devicePartOf),
            [row.device.manufacturer, row.device.model].compactMap { $0 }
                .filter { !$0.isEmpty }
                .joined(separator: DashboardEntityPresenter.separator),
            [row.areaName, row.integrationNames.first].compactMap { $0 }
                .joined(separator: DashboardEntityPresenter.separator),
        ]
        .compactMap { $0 }
        .filter { !$0.isEmpty }
    }

    var body: some View {
        DashboardConfigRow(title: row.name, lines: lines, isDimmed: row.device.disabledBy != nil) {
            if let domain = row.domain {
                DashboardIntegrationIcon(domain: domain)
            } else {
                DashboardConfigIcon(icon: .devicesIcon)
            }
        } trailing: {
            if let batteryId = row.batteryEntityId, let battery = context.states.entity(batteryId) {
                HStack(spacing: 2) {
                    Text(context.presenter.stateText(battery))
                    DashboardConfigIcon(icon: context.presenter.icon(entityId: batteryId, entity: battery))
                        .scaleEffect(0.7)
                }
                .haFont(.subheadline)
                .haTextStyle(.secondary)
                .lineLimit(1)
            } else if row.device.disabledBy != nil {
                Text(strings.config.statusDisabled)
                    .haFont(.subheadline)
                    .haTextStyle(.secondary)
            }
        }
    }
}

#Preview {
    List {
        DashboardDeviceRow(row: DevicesTableRow(
            device: ConfigDevice(id: "remote", name: "Remote", manufacturer: "IKEA of Sweden", model: "E2001"),
            name: "Remote",
            areaName: "Living room",
            integrationNames: ["Zigbee Home Automation"],
            domains: ["zha"],
            batteryEntityId: "sensor.remote_battery"
        ))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
