import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The card a conditional card shows (`hui-conditional-card-editor`): picked first, then edited on a
/// page of its own or swapped for one of another type.
struct DashboardConfigCardField: View {
    @EnvironmentObject private var editing: DashboardConfigEditing
    @EnvironmentObject private var context: DashboardContext
    let request: DashboardSelectorRequest

    private var isPicked: Bool {
        request.value?["type"]?.stringValue?.isEmpty == false
    }

    var body: some View {
        let words = context.strings.form.words
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            if let card = request.value, isPicked {
                HAGroupedList {
                    NavigationLink {
                        DashboardConfigNestedCardPage(value: request.object, context: context)
                    } label: {
                        row(.card(card, context: context))
                    }
                    .buttonStyle(.plain)
                }
                HStack(spacing: DesignSystem.Spaces.one) {
                    Button(words.text("edit_card.copy")) {
                        editing.clipboard.copy(card, kind: .card)
                    }
                    NavigationLink(words.text("card.conditional.change_type")) {
                        picker
                    }
                }
                .buttonStyle(.haCompact(appearance: .plain))
                .frame(maxWidth: .infinity, alignment: .trailing)
            } else {
                HAGroupedList {
                    NavigationLink {
                        picker
                    } label: {
                        DashboardConfigAddRow(title: words.text("edit_card.add"))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var picker: some View {
        DashboardConfigCardPickerPage { request.$value.wrappedValue = $0 }
    }

    private func row(_ item: DashboardConfigItem) -> some View {
        HAListItemBase {
            HAListItemText(headline: item.title, supportingText: item.subtitle, wrapsSupportingText: true)
        } start: {
            EmptyView()
        } end: {
            HAListItemIcon(icon: .chevronRightIcon)
        }
        .haThemedText()
        .contentShape(Rectangle())
    }
}

#Preview {
    NavigationStack {
        DashboardConfigCardField(request: DashboardSelectorRequest(
            selector: .unknown(type: "dashboard_card", options: [:]),
            value: .constant(DashboardConfigPreviewCards.conditional["card"]),
            label: "Card"
        ))
        .padding()
    }
    .dashboardConfigPreview(DashboardConfigPreviewCards.conditional)
}
