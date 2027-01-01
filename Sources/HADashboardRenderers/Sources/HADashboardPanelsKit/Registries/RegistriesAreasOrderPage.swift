import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// The order of the floors and of the areas on each (`dialog-areas-floors-order`), in a sheet:
/// the floors dragged into their order, then each floor with its areas dragged into theirs, then
/// the areas on no floor. An area's menu puts it on another floor, where the frontend drags it
/// there. "Save" waits for a change and sends what the frontend sends: the areas that changed
/// floors, the order of the areas, the order of the floors.
struct RegistriesAreasOrderPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var order: RegistriesAreasOrder
    @State private var error: String?
    @State private var isSaving = false
    private let floors: [String: DashboardFloor]
    private let areas: [String: DashboardArea]

    init(host: Host) {
        self.host = host
        let hass = host.context.hass
        _order = State(initialValue: RegistriesAreasOrder(floors: hass.floors, areas: hass.areas))
        self.floors = Dictionary(hass.floors.map { ($0.floorId, $0) }, uniquingKeysWith: { first, _ in first })
        self.areas = Dictionary(hass.areas.map { ($0.areaId, $0) }, uniquingKeysWith: { first, _ in first })
    }

    var body: some View {
        HAInsetList {
            if let error {
                Section {
                    HAAlertView(error.isEmpty ? strings.reorderFailed : error, alertType: .error)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
            }
            if order.floors.count > 1 {
                Section(strings.floor) {
                    ForEach(order.floors) { floor in
                        floorLabel(floor.id)
                    }
                    .onMove { source, destination in
                        order.moveFloors(fromOffsets: source, toOffset: destination)
                    }
                }
            }
            ForEach(order.floors) { floor in
                Section {
                    if floor.areas.isEmpty {
                        Text(strings.reorderEmptyFloor)
                            .haTextStyle(.secondary)
                    }
                    ForEach(floor.areas, id: \.self) { areaId in
                        areaRow(areaId)
                    }
                    .onMove { source, destination in
                        order.moveAreas(inFloor: floor.id, fromOffsets: source, toOffset: destination)
                    }
                } header: {
                    floorLabel(floor.id)
                }
            }
            if !order.areas.isEmpty {
                Section(order.floors.isEmpty ? strings.areasTitle : strings.areasOther) {
                    ForEach(order.areas, id: \.self) { areaId in
                        areaRow(areaId)
                    }
                    .onMove { source, destination in
                        order.moveAreas(inFloor: nil, fromOffsets: source, toOffset: destination)
                    }
                }
            }
        }
        .environment(\.editMode, .constant(.active))
        .disabled(isSaving)
        .navigationTitle(order.floors.isEmpty ? strings.reorder : strings.reorderTitle)
        .navigationBarTitleDisplayMode(.inline)
        .interactiveDismissDisabled(isSaving || order.isDirty)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(strings.cancel) {
                    dismiss()
                }
                .disabled(isSaving)
            }
            ToolbarItem(placement: .confirmationAction) {
                if isSaving {
                    ProgressView()
                } else {
                    Button(strings.save) {
                        Task {
                            await save()
                        }
                    }
                    .disabled(!order.isDirty)
                }
            }
        }
    }

    private func floorLabel(_ floorId: String) -> some View {
        Label {
            Text(floors[floorId]?.name ?? floorId)
        } icon: {
            MaterialDesignIconsImage(
                icon: MaterialDesignIcons(
                    serversideValueNamed: floors[floorId]?.displayIcon ?? "mdi:home",
                    fallback: .homeIcon
                ),
                size: 20
            )
            .accessibilityHidden(true)
        }
    }

    private func areaRow(_ areaId: String) -> some View {
        let name = areas[areaId]?.name ?? areaId
        return HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            MaterialDesignIconsImage(
                icon: MaterialDesignIcons(
                    serversideValueNamed: areas[areaId]?.icon ?? "mdi:texture-box",
                    fallback: .textureBoxIcon
                ),
                size: 24
            )
            .foregroundStyle(Color.haOnNeutralQuiet)
            .accessibilityHidden(true)
            Text(name)
                .lineLimit(1)
            Spacer(minLength: DesignSystem.Spaces.one)
            if !order.floors.isEmpty {
                floorMenu(areaId, name: name)
            }
        }
    }

    /// The floors an area can be put on, with the one it is on ticked, and no floor at all.
    private func floorMenu(_ areaId: String, name: String) -> some View {
        let current = order.floor(of: areaId)
        return Menu {
            ForEach(order.floors) { floor in
                Button {
                    order.moveArea(areaId, toFloor: floor.id)
                } label: {
                    if floor.id == current {
                        Label(floors[floor.id]?.name ?? floor.id, systemSymbol: .checkmark)
                    } else {
                        Text(floors[floor.id]?.name ?? floor.id)
                    }
                }
            }
            Button {
                order.moveArea(areaId, toFloor: nil)
            } label: {
                if current == nil {
                    Label(strings.areasOther, systemSymbol: .checkmark)
                } else {
                    Text(strings.areasOther)
                }
            }
        } label: {
            MaterialDesignIconsImage(icon: .swapVerticalIcon, size: 24)
                .foregroundStyle(Color.haOnNeutralQuiet)
                .frame(width: 40, height: 40)
        }
        .accessibilityLabel("\(strings.areaFloor): \(name)")
    }

    /// `_save`: the requests one after the other; the first that fails is said, and the sheet
    /// stays.
    private func save() async {
        isSaving = true
        defer { isSaving = false }
        for request in order.requests {
            if let failure = await host.registriesError(request) {
                error = failure
                return
            }
        }
        dismiss()
    }
}

#Preview {
    NavigationStack {
        RegistriesAreasOrderPage(host: DashboardRegistriesPreviewHost())
    }
}
