import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// What a card lists: the entities of an entities or a glance card, the badges of a heading, the
/// elements on a picture (`hui-entities-card-row-editor`, `hui-entity-editor`,
/// `hui-heading-badges-editor`, `hui-picture-elements-card-row-editor`).
struct DashboardConfigRowsField: View {
    @EnvironmentObject private var editing: DashboardConfigEditing
    @EnvironmentObject private var context: DashboardContext
    let request: DashboardSelectorRequest
    let kind: DashboardConfigFormKind
    /// The selector that picks one more, when that is not any entity.
    let picker: HADashboardSelector?

    private var words: DashboardFrontendWords {
        context.strings.form.words
    }

    var body: some View {
        let values = request.list
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            DashboardConfigItemList(
                title: request.label,
                items: values.wrappedValue.map(item),
                values: values,
                removeLabel: words.text(kind == .headingBadge ? "badges.remove" : "ui.common.delete"),
                actions: kind == .element ? .duplicateAtEnd : [],
                question: kind == .element ? question : nil
            ) { index in
                AnyView(DashboardConfigEditorPage(
                    kind: kind,
                    value: DashboardAutomationBindings.element(values, at: index),
                    title: title(values.wrappedValue[index]),
                    context: context
                ))
            }
            add(values)
        }
    }

    private func item(_ value: HADashboardValue) -> DashboardConfigItem {
        switch kind {
        case .headingBadge: .headingBadge(value, context: context)
        case .element: .element(value, context: context)
        default: .row(value, kind: kind, context: context)
        }
    }

    private func title(_ value: HADashboardValue) -> String {
        switch kind {
        case .headingBadge: words.text("sub-element-editor.types.heading-badge")
        case .element: words.text("sub-element-editor.types.element_type", ["type": item(value).title])
        default: words.text("sub-element-editor.types.row")
        }
    }

    private func question(_ value: HADashboardValue) -> String {
        words.text("card.picture-elements.confirm_delete_element", ["type": item(value).title])
    }

    @ViewBuilder
    private func add(_ values: Binding<[HADashboardValue]>) -> some View {
        let stubs = DashboardCardStubs(context: context, dashboard: editing.dashboard)
        switch kind {
        case .headingBadge:
            DashboardConfigAddMenu(
                title: words.text("heading-badges.add"),
                options: ["entity", "button"].map { type in
                    DashboardConfigAddOption(
                        id: type,
                        title: words.text("heading-badges.types.\(type).label"),
                        value: .object(stubs.headingBadge(type))
                    )
                },
                onPick: { values.wrappedValue.append($0) }
            )
        case .element:
            DashboardConfigAddMenu(
                title: words.text("card.picture-elements.new_element"),
                options: DashboardPictureElementType.allCases.filter { ![.unknown, .actionButton].contains($0) }.map {
                    DashboardConfigAddOption(
                        id: $0.rawValue,
                        title: words.text("card.picture-elements.element_types.\($0.rawValue)"),
                        value: .object(stubs.pictureElement($0))
                    )
                },
                onPick: { values.wrappedValue.append($0) }
            )
        default:
            DashboardSelectorView(
                selector: picker ?? .entity(HADashboardEntitySelector(filters: [])),
                value: Binding(get: { nil }, set: { picked in
                    if let picked, picked.stringValue?.isEmpty == false {
                        values.wrappedValue.append([kind.bareKey: picked])
                    }
                }),
                label: words.text("entities.add")
            )
        }
    }
}

#Preview {
    NavigationStack {
        DashboardConfigRowsField(
            request: DashboardSelectorRequest(
                selector: .unknown(type: "dashboard_rows", options: [:]),
                value: .constant(DashboardConfigPreviewCards.entities["entities"]),
                label: "Entities"
            ),
            kind: .row,
            picker: nil
        )
        .padding()
    }
    .dashboardConfigPreview(DashboardConfigPreviewCards.entities)
}
