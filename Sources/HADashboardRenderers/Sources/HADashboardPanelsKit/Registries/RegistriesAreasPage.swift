import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// The areas page of Home Assistant's settings (`ha-config-areas-dashboard`) with its dialogs
/// (`dialog-area-registry-detail`, `dialog-floor-registry-detail`): a section for each floor with
/// its areas, then the areas on no floor. An area pushes its page, where it is edited; a floor's
/// menu edits it or deletes it after asking; the bar's plus adds an area or a floor.
public struct RegistriesAreasPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @ObservedObject private var context: DashboardContext
    @State private var presenting: RegistriesAreasTarget?
    @State private var deleting: DashboardFloor?
    @State private var failure: String?

    public init(host: Host) {
        self.host = host
        self.context = host.context
    }

    public var body: some View {
        let overview = AreasOverview(hass: context.hass)
        HAInsetList {
            if overview.isEmpty {
                Section {
                    DashboardConfigEmptyRow(text: strings.areasNone)
                }
            }
            ForEach(overview.floors) { floor in
                Section {
                    ForEach(floor.areas, id: \.areaId) { area in
                        row(area, stats: overview.stats[area.areaId])
                    }
                } header: {
                    floorHeader(floor.floor)
                }
            }
            if !overview.otherAreas.isEmpty {
                Section(overview.floors.isEmpty ? strings.areasTitle : strings.areasOther) {
                    ForEach(overview.otherAreas, id: \.areaId) { area in
                        row(area, stats: overview.stats[area.areaId])
                    }
                }
            }
        }
        .navigationTitle(strings.areasTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            // `areas.picker.reorder`: the order of the floors and of the areas on each.
            if !overview.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        presenting = .reorder
                    } label: {
                        Label(strings.reorder, systemSymbol: .arrowUpArrowDown)
                    }
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button {
                        presenting = .newArea
                    } label: {
                        Label(strings.area, systemSymbol: .squareDashed)
                        Text(strings.areaDescription)
                    }
                    Button {
                        presenting = .newFloor
                    } label: {
                        Label(strings.floor, systemSymbol: .squareStack3dUp)
                        Text(strings.floorDescription)
                    }
                } label: {
                    Label(strings.addToHome, systemSymbol: .plus)
                }
            }
        }
        .registriesSheet(host: host, item: $presenting) { target in
            switch target {
            case .newArea:
                RegistriesAreaEditorPage(host: host, areaId: nil)
            case .newFloor:
                RegistriesFloorEditorPage(host: host, floorId: nil)
            case let .floor(floorId):
                RegistriesFloorEditorPage(host: host, floorId: floorId)
            case .reorder:
                RegistriesAreasOrderPage(host: host)
            }
        }
        .alert(strings.floorDeleteTitle, isPresented: isAskingToDelete, presenting: deleting) { floor in
            Button(strings.delete, role: .destructive) {
                Task { failure = await host.registriesError(.deleteFloor(floorId: floor.floorId)) }
            }
            Button(strings.cancel, role: .cancel) {}
        } message: { _ in
            Text(strings.floorDeleteText)
        }
        .alert(
            failure.map { $0.isEmpty ? strings.unknownError : $0 } ?? "",
            isPresented: Binding(get: { failure != nil }, set: { if !$0 { failure = nil } })
        ) {
            Button(strings.ok, role: .cancel) {}
        }
        .environmentObject(context)
    }

    private var isAskingToDelete: Binding<Bool> {
        Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } })
    }

    private func floorHeader(_ floor: DashboardFloor) -> some View {
        HStack {
            Label {
                Text(floor.name)
            } icon: {
                MaterialDesignIconsImage(
                    icon: MaterialDesignIcons(serversideValueNamed: floor.displayIcon, fallback: .homeIcon),
                    size: 16
                )
            }
            Spacer()
            Menu {
                Button {
                    presenting = .floor(floorId: floor.floorId)
                } label: {
                    Label(strings.floorEdit, systemSymbol: .pencil)
                }
                Button(role: .destructive) {
                    deleting = floor
                } label: {
                    Label(strings.floorDelete, systemSymbol: .trash)
                }
            } label: {
                Image(systemSymbol: .ellipsis)
                    .frame(width: 32, height: 24)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(floor.name)
        }
    }

    private func row(_ area: DashboardArea, stats: AreaStats?) -> some View {
        NavigationLink {
            RegistriesAreaPage(host: host, areaId: area.areaId)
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
            stats.devices > 0 ? panelStrings.config.countDevices(stats.devices) : nil,
            stats.services > 0 ? panelStrings.config.countServices(stats.services) : nil,
            stats.entities > 0 ? panelStrings.config.countEntities(stats.entities) : nil,
        ].compactMap { $0 }
        let formatter = ListFormatter()
        formatter.locale = context.presenter.language
        return formatter.string(from: parts) ?? parts.joined(separator: ", ")
    }
}

#Preview {
    NavigationStack {
        RegistriesAreasPage(host: DashboardRegistriesPreviewHost())
    }
}
