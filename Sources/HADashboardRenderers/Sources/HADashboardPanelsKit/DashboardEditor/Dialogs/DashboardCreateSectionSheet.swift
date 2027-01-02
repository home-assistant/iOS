import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// What a new section is (`hui-dialog-create-section`): one to put cards in, one that fills itself, or
/// the one that was copied.
struct DashboardCreateSectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var model: DashboardEditorModel
    @EnvironmentObject private var context: DashboardContext
    /// The automatic section that was picked, on its way to its own dialog.
    @State private var section: HADashboardValue?
    @State private var picksStrategy = false

    let viewIndex: Int
    let services: DashboardConfigServices

    var body: some View {
        if let section {
            DashboardSectionEditorSheet(
                item: DashboardEditorItem(
                    kind: .section,
                    path: DashboardConfigPath.view(viewIndex).appending("sections"),
                    isNew: true,
                    value: section
                ),
                model: model,
                services: services
            )
        } else {
            choices
        }
    }

    private var choices: some View {
        let words = context.strings.form.words
        return NavigationStack {
            ScrollView {
                HAGroupedList {
                    choice("manual", icon: .viewGridPlusOutlineIcon) {
                        model.addSection(toView: viewIndex)
                        dismiss()
                    }
                    choice("automatic", icon: .autoFixIcon, end: .chevronRightIcon) {
                        picksStrategy = true
                    }
                    if model.clipboard.section != nil {
                        choice("paste", icon: .contentPasteIcon) {
                            model.pasteSection(toView: viewIndex)
                            dismiss()
                        }
                    }
                }
                .padding(DesignSystem.Spaces.two)
            }
            .navigationDestination(isPresented: $picksStrategy) {
                DashboardSectionStrategyPicker { type in
                    section = ["strategy": DashboardSectionGenerator(context: context).stub(type)]
                }
            }
            .navigationTitle(words.text("create_section.header"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
        }
        .haSoftTopEdge()
    }

    private func text(_ key: String) -> some View {
        HAListItemText(
            headline: context.strings.form.words.text("create_section.\(key)"),
            supportingText: context.strings.form.words.text("create_section.\(key)_description"),
            wrapsSupportingText: true
        )
    }

    private func choice(
        _ key: String,
        icon: MaterialDesignIcons,
        end: MaterialDesignIcons? = nil,
        action: @escaping () -> Void
    ) -> some View {
        HAListItemButton(action: action) {
            text(key)
        } start: {
            HAListItemIcon(icon: icon)
        } end: {
            if let end {
                HAListItemIcon(icon: end)
            }
        }
    }
}

#Preview {
    DashboardCreateSectionSheet(
        viewIndex: 0,
        services: DashboardConfigServices(host: DashboardEditorDemoFixtures.host())
    )
    .dashboardEditorPreview()
}
