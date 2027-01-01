import HADashboardUIKit
import SwiftUI

/// The floor editor (`dialog-floor-registry-detail`): a new floor, or one that exists with its id
/// above the form. Saving it then moves the areas picked onto the floor and those taken out off
/// it, as the areas page does after the dialog.
struct RegistriesFloorEditorPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @Environment(\.registriesIsPushed) private var isPushed
    @ObservedObject var host: Host
    /// The floor to change, `nil` for a new one.
    let floorId: String?
    var onDone: () -> Void = {}
    @State private var data: [String: HADashboardValue]?
    /// What went wrong when the entry was read; `nil` while it is.
    @State private var failure: String??
    /// The floor made by an attempt whose areas were not all moved.
    @State private var createdId: String?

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
                DashboardSystemLoadingView(failure: failure)
                    .toolbar {
                        // The form has its own, once there is one.
                        if !isPushed {
                            ToolbarItem(placement: .cancellationAction) {
                                DashboardDismissButton(isNew: false, cancelTitle: strings.cancel)
                            }
                        }
                    }
            }
        }
        .task {
            await load()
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
        var areasBefore = areasBefore
        if let createdId {
            // Some of its areas may have been moved already, and taken out of the form since.
            switch await host.config(.areas) {
            case let .success(areas):
                areasBefore = (areas.arrayValue ?? []).filter { $0["floor_id"]?.stringValue == createdId }
                    .compactMap { $0["area_id"]?.stringValue }
            case let .failure(error):
                return error.message ?? ""
            }
        }
        // One made by an attempt whose areas were not all moved is changed, rather than made again.
        switch await host.registries(RegistriesFloorEditor.request(data, floorId: floorId ?? createdId)) {
        case let .failure(error):
            return error.message ?? ""
        case let .success(answer):
            guard let savedId = floorId ?? createdId ?? answer["floor_id"]?.stringValue else {
                return nil
            }
            if floorId == nil {
                createdId = savedId
            }
            for request in RegistriesFloorEditor.areaRequests(data, floorId: savedId, areasBefore: areasBefore) {
                if let failure = await host.registriesError(request) {
                    return failure
                }
            }
            return nil
        }
    }

    /// The floor's entry as the server lists it. Nothing less is edited: saving writes all of it, and its
    /// aliases would be taken from it.
    private func load() async {
        guard let floorId else {
            data = RegistriesFloorEditor.data(of: nil, areaIds: [])
            return
        }
        switch await host.config(.floors) {
        case let .success(floors):
            guard let entry = floors.arrayValue?.first(where: { $0["floor_id"]?.stringValue == floorId }) else {
                failure = .some(nil)
                return
            }
            data = RegistriesFloorEditor.data(of: entry, areaIds: areasBefore)
        case let .failure(error):
            failure = .some(error.message)
        }
    }
}

#Preview {
    NavigationStack {
        RegistriesFloorEditorPage(host: DashboardRegistriesPreviewHost(), floorId: nil)
    }
}
