import HADashboardUIKit
import SwiftUI

/// The area editor (`dialog-area-registry-detail`): a new area, or one that exists with its id
/// above the form and the button that deletes it after asking. It reads the area's entry from the
/// server first, for what the dashboard's context does not hold (aliases, labels, occupancy).
struct RegistriesAreaEditorPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject var host: Host
    /// The area to change, `nil` for a new one.
    let areaId: String?
    var onDone: () -> Void = {}
    /// Called with a new area's id once the server made it.
    var onCreated: (String) -> Void = { _ in }
    /// Called once the area is deleted, for a page about it to leave.
    var onDeleted: () -> Void = {}
    @State private var data: [String: HADashboardValue]?

    var body: some View {
        Group {
            if let data {
                form(data)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .task {
            data = await load()
        }
    }

    private func form(_ data: [String: HADashboardValue]) -> some View {
        RegistriesFormPage(
            host: host,
            title: areaId == nil ? strings.areaCreate : strings.areaUpdate,
            fields: RegistriesAreaEditor.fields(strings),
            data: data,
            labels: RegistriesAreaEditor.labels(strings),
            helpers: RegistriesAreaEditor.helpers(strings),
            saveTitle: areaId == nil ? strings.create : strings.save,
            isNew: areaId == nil,
            needsChange: areaId != nil,
            save: { await host.saveArea($0, areaId: areaId, original: data, onCreated: onCreated) },
            deletion: areaId.map { areaId in
                RegistriesDeletion(
                    button: strings.delete,
                    title: strings.areaDeleteTitle(data["name"]?.stringValue ?? areaId),
                    text: strings.areaDeleteText,
                    confirm: strings.delete,
                    run: {
                        let failure = await host.registriesError(.deleteArea(areaId: areaId))
                        if failure == nil {
                            onDeleted()
                        }
                        return failure
                    }
                )
            },
            onDone: onDone,
            inset: RegistriesPictureField.inset(
                host: host,
                after: RegistriesAreaEditor.pictureFollows,
                crop: .area
            ),
            header: { _ in
                if let areaId {
                    HAListItemText(headline: strings.areaId, supportingText: areaId)
                }
            }
        )
    }

    /// The area's entry as the server lists it, else what the context knows of it.
    private func load() async -> [String: HADashboardValue] {
        guard let areaId else {
            return RegistriesAreaEditor.data(of: nil)
        }
        if case let .success(areas) = await host.config(.areas),
           let entry = areas.arrayValue?.first(where: { $0["area_id"]?.stringValue == areaId }) {
            return RegistriesAreaEditor.data(of: entry)
        }
        guard let area = host.context.hass.areas.first(where: { $0.areaId == areaId }) else {
            return RegistriesAreaEditor.data(of: nil)
        }
        var entry: [String: HADashboardValue] = ["name": .string(area.name)]
        entry["icon"] = area.icon.map(HADashboardValue.string)
        entry["floor_id"] = area.floorId.map(HADashboardValue.string)
        entry["picture"] = area.picture.map(HADashboardValue.string)
        entry["temperature_entity_id"] = area.temperatureEntityId.map(HADashboardValue.string)
        entry["humidity_entity_id"] = area.humidityEntityId.map(HADashboardValue.string)
        return RegistriesAreaEditor.data(of: .object(entry))
    }
}

#Preview {
    NavigationStack {
        RegistriesAreaEditorPage(host: DashboardRegistriesPreviewHost(), areaId: "living_room")
    }
}
