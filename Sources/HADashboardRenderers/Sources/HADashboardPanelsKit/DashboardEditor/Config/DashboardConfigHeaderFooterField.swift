import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// What an entities card draws over or under its rows (`hui-header-footer-editor`): a graph, a
/// picture or a row of buttons.
struct DashboardConfigHeaderFooterField: View {
    @EnvironmentObject private var editing: DashboardConfigEditing
    @EnvironmentObject private var context: DashboardContext
    let request: DashboardSelectorRequest
    /// Which of the two it is.
    let place: String

    private var words: DashboardFrontendWords {
        context.strings.form.words
    }

    var body: some View {
        let name = words.text("header-footer.\(place)")
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            if let value = request.value, !value.isNull {
                Text(name)
                    .haFont(.subheadline)
                    .haTextStyle(.secondary)
                HAGroupedList {
                    HStack(spacing: .zero) {
                        NavigationLink {
                            DashboardConfigEditorPage(
                                kind: .headerFooter,
                                value: request.object,
                                title: words.text("sub-element-editor.types.\(place)"),
                                context: context
                            )
                        } label: {
                            row(value["type"]?.stringValue ?? "")
                        }
                        .buttonStyle(.plain)
                        HAIconButton(icon: .deleteIcon, label: "\(words.text("ui.common.delete")): \(name)") {
                            request.$value.wrappedValue = nil
                        }
                    }
                    .background(Color.haCardBackground)
                }
            } else {
                let stubs = DashboardCardStubs(context: context, dashboard: editing.dashboard)
                DashboardConfigAddMenu(
                    title: words.text("header-footer.choose_header_footer", ["type": name]),
                    options: ["graph", "picture", "buttons"].map {
                        DashboardConfigAddOption(id: $0, title: title($0), value: .object(stubs.headerFooter($0)))
                    },
                    onPick: { request.$value.wrappedValue = $0 }
                )
            }
        }
    }

    private func title(_ type: String) -> String {
        ["graph", "picture", "buttons"].contains(type) ? words.text("header-footer.types.\(type).name") : type
    }

    private func row(_ type: String) -> some View {
        HAListItemBase {
            HAListItemText(headline: title(type))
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
        DashboardConfigHeaderFooterField(
            request: DashboardSelectorRequest(
                selector: .unknown(type: "dashboard_header_footer", options: [:]),
                value: .constant(DashboardConfigPreviewCards.entities["footer"]),
                label: "Footer"
            ),
            place: "footer"
        )
        .padding()
    }
    .dashboardConfigPreview(DashboardConfigPreviewCards.entities)
}
