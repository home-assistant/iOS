import HADashboardUIKit
import SwiftUI

/// The areas page of Home Assistant's settings (`ha-config-areas-dashboard`), drawn the way the
/// app's settings are: a section for each floor with its areas, then the areas on no floor, each
/// with what it holds. An area pushes its page.
public struct DashboardAreasPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        let overview = AreasOverview(hass: context.hass)
        HAInsetList {
            if overview.isEmpty {
                Section {
                    Text(strings.config.areasNoAreas)
                        .haTextStyle(.secondary)
                }
            }
            ForEach(overview.floors) { floor in
                Section {
                    ForEach(floor.areas, id: \.areaId) { area in
                        row(area, stats: overview.stats[area.areaId])
                    }
                } header: {
                    Label {
                        Text(floor.floor.name)
                    } icon: {
                        MaterialDesignIconsImage(
                            icon: MaterialDesignIcons(
                                serversideValueNamed: floor.floor.displayIcon,
                                fallback: .homeIcon
                            ),
                            size: 16
                        )
                    }
                }
            }
            if !overview.otherAreas.isEmpty {
                Section(overview.floors.isEmpty ? strings.config.areasTitle : strings.config.areasOtherAreas) {
                    ForEach(overview.otherAreas, id: \.areaId) { area in
                        row(area, stats: overview.stats[area.areaId])
                    }
                }
            }
        }
        .navigationTitle(strings.config.areasTitle)
        .navigationBarTitleDisplayMode(.large)
    }

    private func row(_ area: DashboardArea, stats: AreaStats?) -> some View {
        NavigationLink {
            RegistriesDestinationOr(address: RegistriesRoute.area(areaId: area.areaId).address) {
                DashboardAreaPage(host: host, areaId: area.areaId)
            }
            .modifier(host.surroundings())
        } label: {
            DashboardConfigRow(title: area.name, lines: [summary(stats)].filter { !$0.isEmpty }) {
                DashboardAreaPicture(area: area)
            }
        }
    }

    /// "2 devices, 1 service and 5 entities", leaving out what there is none of.
    private func summary(_ stats: AreaStats?) -> String {
        guard let stats else {
            return ""
        }
        let parts = [
            stats.devices > 0 ? strings.config.countDevices(stats.devices) : nil,
            stats.services > 0 ? strings.config.countServices(stats.services) : nil,
            stats.entities > 0 ? strings.config.countEntities(stats.entities) : nil,
        ].compactMap { $0 }
        let formatter = ListFormatter()
        formatter.locale = context.presenter.language
        return formatter.string(from: parts) ?? parts.joined(separator: ", ")
    }
}

#Preview {
    NavigationStack {
        DashboardAreasPage(host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
