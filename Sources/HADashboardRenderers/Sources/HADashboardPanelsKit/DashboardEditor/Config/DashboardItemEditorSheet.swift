import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The dialog of a card or a badge (`hui-dialog-edit-card`, `hui-dialog-edit-badge`): its form or its
/// YAML under how it looks. A new one is picked first (`hui-dialog-create-card`,
/// `hui-dialog-create-badge`); one suggested for an entity goes on the dashboard as it is.
struct DashboardItemEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var model: DashboardEditorModel
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var editing: DashboardConfigEditing
    @State private var isPicking: Bool
    /// What the user started from: the card as it is saved, or as it was picked.
    @State private var original: HADashboardValue

    private let item: DashboardEditorItem

    init(item: DashboardEditorItem, model: DashboardEditorModel, services: DashboardConfigServices) {
        let value = item.kind == .badge ? Self.badge(item.value) : item.value ?? [:]
        self.item = item
        _original = State(initialValue: value)
        _isPicking = State(initialValue: item.value == nil)
        _editing = StateObject(wrappedValue: DashboardConfigEditing(
            root: value,
            kind: item.kind == .badge ? .badge : .card,
            grid: DashboardConfigGridPlace(card: item.path, in: model.document),
            dashboard: model.document.raw,
            strings: model.strings,
            clipboard: model.clipboard,
            services: services
        ))
    }

    var body: some View {
        DashboardEditorDialog(editing: editing, isChanged: isChanged) {
            if isPicking {
                DashboardConfigCardPicker(
                    context: context,
                    dashboard: editing.dashboard,
                    kind: editing.kind,
                    onPick: pick
                )
            } else {
                editor
            }
        }
    }

    private var editor: some View {
        let words = context.strings.form.words
        return DashboardConfigEditorPage(
            kind: editing.kind,
            value: $editing.root,
            title: editing.kind == .badge
                ? DashboardConfigTitle.badge(editing.root, words: words)
                : DashboardConfigTitle.card(editing.root, words: words),
            context: context,
            isRoot: true
        )
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                ConfirmButton(model.strings.save) {
                    save(editing.root)
                }
                .disabled(editing.hasProblem || !item.isNew && !isChanged)
            }
        }
    }

    /// A badge that is nothing but an entity, written out as `ensureBadgeConfig` does.
    private static func badge(_ value: HADashboardValue?) -> HADashboardValue {
        guard let entity = value?.stringValue else {
            return value ?? [:]
        }
        return ["type": "entity", "entity": .string(entity), "show_name": true]
    }

    private var isChanged: Bool {
        editing.hasProblem && original["type"]?.stringValue?.isEmpty == false || editing.root != original
    }

    private func pick(_ card: HADashboardValue, isSuggestion: Bool) {
        if isSuggestion {
            save(card)
        } else {
            original = card
            editing.root = card
            isPicking = false
        }
    }

    private func save(_ card: HADashboardValue) {
        model.save(card, as: item)
        dismiss()
    }
}

#Preview {
    let host = DashboardEditorDemoFixtures.host()
    DashboardItemEditorSheet(
        item: DashboardEditorItem(
            kind: .card,
            path: DashboardConfigPath(string: "views/0/sections/0/cards/1"),
            isNew: false,
            value: ["type": "tile", "entity": "light.ceiling"]
        ),
        model: DashboardEditorDemoFixtures.model(host: host),
        services: DashboardConfigServices(host: host)
    )
    .dashboardEditorPreview()
}
