import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The dialog of a section (`hui-dialog-edit-section`): its width, its background, who sees it, and
/// what fills an automatic one.
struct DashboardSectionEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var model: DashboardEditorModel
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var editing: DashboardConfigEditing

    private let item: DashboardEditorItem
    private let original: HADashboardValue

    init(item: DashboardEditorItem, model: DashboardEditorModel, services: DashboardConfigServices) {
        let value = item.value ?? [:]
        let views = model.document.views
        let view = item.path.viewIndex.flatMap { views.indices.contains($0) ? views[$0] : nil }
        self.item = item
        self.original = value
        _editing = StateObject(wrappedValue: DashboardConfigEditing(
            root: value,
            kind: .section,
            viewColumns: view?[DashboardViewSettings.maxColumnsKey]?.intValue ?? HADashboardView.defaultMaxColumns,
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
                kind: .section,
                value: $editing.root,
                title: DashboardConfigTitle.section(editing.root, words: context.strings.form.words),
                context: context,
                surroundings: [DashboardViewSettings.maxColumnsKey: .number(Double(editing.viewColumns))],
                isRoot: true
            )
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    ConfirmButton(model.strings.save) {
                        model.save(editing.root, as: item)
                        dismiss()
                    }
                    .disabled(editing.hasProblem || !item.isNew && !isChanged)
                }
            }
        }
    }
}

#Preview {
    let host = DashboardEditorDemoFixtures.host()
    DashboardSectionEditorSheet(
        item: DashboardEditorItem(
            kind: .section,
            path: .section(0, inView: 0),
            isNew: false,
            value: DashboardEditorDemoFixtures.sectionsView["sections"]?.arrayValue?.first
        ),
        model: DashboardEditorDemoFixtures.model(host: host),
        services: DashboardConfigServices(host: host)
    )
    .dashboardEditorPreview()
}
