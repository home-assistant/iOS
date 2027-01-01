import HADashboardUIKit
import SwiftUI

/// The area editor (`dialog-area-registry-detail`): a new area, or one that exists with its id
/// above the form and the button that deletes it after asking. It reads the area's entry from the
/// server first, for what the dashboard's context does not hold (aliases, labels, occupancy).
struct RegistriesAreaEditorPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @Environment(\.registriesIsPushed) private var isPushed
    @ObservedObject var host: Host
    /// The area to change, `nil` for a new one.
    let areaId: String?
    var onDone: () -> Void = {}
    /// Called with a new area's id once the server made it.
    var onCreated: (String) -> Void = { _ in }
    /// Called once the area is deleted, for a page about it to leave.
    var onDeleted: () -> Void = {}
    @State private var data: [String: HADashboardValue]?
    /// What went wrong when the entry was read; `nil` while it is.
    @State private var failure: String??

    var body: some View {
        Group {
            if let data {
                form(data)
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

    /// The area's entry as the server lists it. Nothing less is edited: saving writes all of it, and what
    /// is not known, its aliases or its labels, would be taken from it.
    private func load() async {
        guard let areaId else {
            data = RegistriesAreaEditor.data(of: nil)
            return
        }
        switch await host.config(.areas) {
        case let .success(areas):
            guard let entry = areas.arrayValue?.first(where: { $0["area_id"]?.stringValue == areaId }) else {
                failure = .some(nil)
                return
            }
            data = RegistriesAreaEditor.data(of: entry)
        case let .failure(error):
            failure = .some(error.message)
        }
    }
}

#Preview {
    NavigationStack {
        RegistriesAreaEditorPage(host: DashboardRegistriesPreviewHost(), areaId: "living_room")
    }
}
