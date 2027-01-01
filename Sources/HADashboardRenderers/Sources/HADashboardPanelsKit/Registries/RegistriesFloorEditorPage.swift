import HADashboardUIKit
import SwiftUI

/// The floor editor (`dialog-floor-registry-detail`): a new floor, or one that exists with its id
/// above the form. Saving it then moves the areas picked onto the floor and those taken out off
/// it, as the areas page does after the dialog.
struct RegistriesFloorEditorPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject var host: Host
    /// The floor to change, `nil` for a new one.
    let floorId: String?
    var onDone: () -> Void = {}
    @State private var data: [String: HADashboardValue]?

    var body: some View {
        Group {
            if let data {
                RegistriesFormPage(
                    host: host,
                    title: floorId == nil ? strings.floorCreate : strings.floorUpdate,
                    fields: RegistriesFloorEditor.fields(strings),
                    data: data,
                    labels: RegistriesFloorEditor.labels(strings),
                    helpers: RegistriesFloorEditor.helpers(strings),
                    saveTitle: floorId == nil ? strings.create : strings.save,
                    isNew: floorId == nil,
                    needsChange: floorId != nil,
                    save: { await save($0) },
                    onDone: onDone,
                    header: { _ in
                        if let floorId {
                            HAListItemText(headline: strings.floorId, supportingText: floorId)
                        }
                    }
                )
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .task {
            data = await load()
        }
    }

    /// The areas on the floor today, as the context knows them.
    private var areasBefore: [String] {
        guard let floorId else {
            return []
        }
        return host.context.hass.areas.filter { $0.floorId == floorId }.map(\.areaId)
    }

    private func save(_ data: [String: HADashboardValue]) async -> String? {
        switch await host.registries(RegistriesFloorEditor.request(data, floorId: floorId)) {
        case let .failure(error):
            return error.message ?? ""
        case let .success(answer):
            guard let savedId = floorId ?? answer["floor_id"]?.stringValue else {
                return nil
            }
            for request in RegistriesFloorEditor.areaRequests(data, floorId: savedId, areasBefore: areasBefore) {
                _ = await host.registries(request)
            }
            return nil
        }
    }

    /// The floor's entry as the server lists it, else what the context knows of it.
    private func load() async -> [String: HADashboardValue] {
        guard let floorId else {
            return RegistriesFloorEditor.data(of: nil, areaIds: [])
        }
        if case let .success(floors) = await host.config(.floors),
           let entry = floors.arrayValue?.first(where: { $0["floor_id"]?.stringValue == floorId }) {
            return RegistriesFloorEditor.data(of: entry, areaIds: areasBefore)
        }
        guard let floor = host.context.hass.floors.first(where: { $0.floorId == floorId }) else {
            return RegistriesFloorEditor.data(of: nil, areaIds: areasBefore)
        }
        var entry: [String: HADashboardValue] = ["name": .string(floor.name)]
        entry["icon"] = floor.icon.map(HADashboardValue.string)
        entry["level"] = floor.level.map { .number(Double($0)) }
        return RegistriesFloorEditor.data(of: .object(entry), areaIds: areasBefore)
    }
}

#Preview {
    NavigationStack {
        RegistriesFloorEditorPage(host: DashboardRegistriesPreviewHost(), floorId: nil)
    }
}
