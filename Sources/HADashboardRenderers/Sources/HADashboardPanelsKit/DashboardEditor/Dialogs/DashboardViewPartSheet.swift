import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// How the header or the footer of a view is laid out (`hui-dialog-edit-view-header`,
/// `hui-dialog-edit-view-footer`). The cards in them have their own dialogs.
struct DashboardViewPartSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var model: DashboardEditorModel
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var editing: DashboardConfigEditing

    private let part: DashboardViewPart
    private let viewIndex: Int
    private let original: HADashboardValue

    init(
        part: DashboardViewPart,
        viewIndex: Int,
        model: DashboardEditorModel,
        services: DashboardConfigServices
    ) {
        let views = model.document.views
        let value = views.indices.contains(viewIndex) ? views[viewIndex][part.rawValue] : nil
        self.part = part
        self.viewIndex = viewIndex
        self.original = value ?? [:]
        _editing = StateObject(wrappedValue: DashboardConfigEditing(
            root: value ?? [:],
            kind: part.formKind,
            dashboard: model.document.raw,
            strings: model.strings,
            clipboard: model.clipboard,
            services: services
        ))
    }

    var body: some View {
        let isChanged = editing.hasProblem || editing.root != original
        DashboardEditorDialog(editing: editing, isChanged: isChanged) {
            DashboardConfigEditorPage(
                kind: part.formKind,
                value: $editing.root,
                title: context.strings.form.words.text("\(editing.wordBase).header"),
                context: context,
                isRoot: true
            )
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    ConfirmButton(model.strings.save) {
                        model.save(editing.root, as: part, ofView: viewIndex)
                        dismiss()
                    }
                    .disabled(editing.hasProblem || !isChanged)
                }
            }
        }
    }
}

#Preview {
    let host = DashboardEditorDemoFixtures.host()
    DashboardViewPartSheet(
        part: .header,
        viewIndex: 0,
        model: DashboardEditorDemoFixtures.model(host: host),
        services: DashboardConfigServices(host: host)
    )
    .dashboardEditorPreview()
}
