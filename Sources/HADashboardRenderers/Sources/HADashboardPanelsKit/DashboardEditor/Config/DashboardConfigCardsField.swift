import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The cards of a stack or a grid (`hui-stack-card-editor`), each opened in an editor of its own.
struct DashboardConfigCardsField: View {
    @EnvironmentObject private var editing: DashboardConfigEditing
    @EnvironmentObject private var context: DashboardContext
    let request: DashboardSelectorRequest

    var body: some View {
        let words = context.strings.form.words
        let values = request.list
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            DashboardConfigItemList(
                title: request.label,
                items: values.wrappedValue.map { .card($0, context: context) },
                values: values,
                removeLabel: words.text("edit_card.delete"),
                actions: [.duplicate, .copy, .cut],
                onCopy: { editing.clipboard.copy($0, kind: .card) }
            ) { index in
                AnyView(DashboardConfigNestedCardPage(
                    value: DashboardAutomationBindings.element(values, at: index),
                    context: context
                ))
            }
            HAGroupedList {
                NavigationLink {
                    DashboardConfigCardPickerPage { values.wrappedValue.append($0) }
                } label: {
                    DashboardConfigAddRow(title: words.text("edit_card.add"))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardConfigCardsField(request: DashboardSelectorRequest(
            selector: .unknown(type: "dashboard_cards", options: [:]),
            value: .constant(DashboardConfigPreviewCards.stack["cards"]),
            label: "Cards"
        ))
        .padding()
    }
    .dashboardConfigPreview(DashboardConfigPreviewCards.stack)
}
