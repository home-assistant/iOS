import HADashboardUIKit
import SwiftUI

/// The energy page of Home Assistant's settings (`ha-config-energy`), drawn the way the app's
/// settings are: what the energy dashboard reads for the grid, solar panels, home batteries, gas
/// and water, and the individual devices, each by its statistic's name. It only shows them: they
/// are changed on the server.
public struct DashboardEnergyConfigurationPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @State private var names: [String: String] = [:]

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        let preferences = host.energyPreferences
        HAInsetList {
            if !preferences.gridImport.isEmpty || !preferences.gridExport.isEmpty {
                Section(strings.energyGrid) {
                    statistics(
                        preferences.gridImport,
                        icon: .transmissionTowerImportIcon,
                        detail: strings.energyFromGrid
                    )
                    statistics(preferences.gridExport, icon: .transmissionTowerExportIcon, detail: strings.energyToGrid)
                }
            }
            if !preferences.solar.isEmpty {
                Section {
                    statistics(preferences.solar, icon: .solarPowerIcon)
                } header: {
                    Text(strings.energySolar)
                } footer: {
                    Text(strings.energySolarDescription)
                }
            }
            if !preferences.batteryIn.isEmpty || !preferences.batteryOut.isEmpty {
                Section(strings.energyBattery) {
                    statistics(preferences.batteryIn, icon: .batteryArrowUpIcon, detail: strings.energyIntoBattery)
                    statistics(preferences.batteryOut, icon: .batteryArrowDownIcon, detail: strings.energyOutOfBattery)
                }
            }
            if !preferences.gas.isEmpty {
                Section {
                    statistics(preferences.gas, icon: .fireIcon)
                } header: {
                    Text(strings.energyGas)
                } footer: {
                    Text(strings.energyGasDescription)
                }
            }
            if !preferences.water.isEmpty {
                Section {
                    statistics(preferences.water, icon: .waterIcon)
                } header: {
                    Text(strings.energyWater)
                } footer: {
                    Text(strings.energyWaterDescription)
                }
            }
            devices(preferences.devices, title: strings.energyDevices, icon: .devicesIcon)
            devices(preferences.waterDevices, title: strings.energyWaterDevices, icon: .waterIcon)
            devices(preferences.gasDevices, title: strings.energyGasDevices, icon: .fireIcon)
            Section {} footer: {
                Text(strings.energyNewDeviceInfo)
            }
        }
        .navigationTitle(strings.energyTitle)
        .navigationBarTitleDisplayMode(.large)
        .task {
            let metadata = await host.statisticsMetadata(of: preferences.allStatistics)
            names = metadata.compactMapValues(\.name)
        }
    }

    @ViewBuilder
    private func devices(_ devices: [EnergyDashboardPreferences.Device], title: String, icon: MaterialDesignIcons)
        -> some View {
        if !devices.isEmpty {
            Section(title) {
                ForEach(devices, id: \.statistic) { device in
                    row(device.statistic, name: device.name, icon: icon, detail: nil)
                }
            }
        }
    }

    private func statistics(_ ids: [String], icon: MaterialDesignIcons, detail: String? = nil) -> some View {
        ForEach(ids, id: \.self) { statistic in
            row(statistic, name: nil, icon: icon, detail: detail)
        }
    }

    private func row(_ statistic: String, name: String?, icon: MaterialDesignIcons, detail: String?) -> some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(name ?? self.name(of: statistic))
                Text(detail ?? statistic)
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
            }
        } icon: {
            MaterialDesignIconsImage(icon: icon, size: 24)
                .haTextStyle(.secondary)
        }
    }

    /// A statistic by its entity's name, or the name the recorder keeps for it.
    private func name(of statistic: String) -> String {
        if context.states.entity(statistic) != nil {
            return context.entityName(statistic)
        }
        return names[statistic] ?? statistic
    }
}

#Preview {
    let host = DashboardPanelsPreviewHost()
    NavigationStack {
        DashboardEnergyConfigurationPage(host: host)
    }
    .environmentObject(host.context)
}
