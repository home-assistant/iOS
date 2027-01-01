import HADashboardUIKit
import SwiftUI

/// Adds something to what the history and activity pages show: an entity, a device, an area or
/// a floor, found by its name. The frontend's "Add target" picker, as a searchable list in
/// sections.
struct DashboardTargetPicker: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    let context: DashboardContext
    /// What is picked already, which is not offered again.
    let excluded: Set<HistoryTarget.Item>
    let onPick: (HistoryTarget.Item) -> Void

    var body: some View {
        let words = query.trimmingCharacters(in: .whitespaces)
        let sections = DashboardTargetChoice.all(in: context).map { section in
            (section.kind, section.choices.filter { choice in
                !excluded.contains(choice.item) && (
                    words.isEmpty || choice.name.localizedStandardContains(words)
                        || (choice.context?.localizedStandardContains(words) ?? false)
                )
            })
        }.filter { !$0.1.isEmpty }
        NavigationStack {
            HAInsetList {
                ForEach(sections, id: \.0) { kind, choices in
                    Section(kind.title(strings)) {
                        ForEach(choices) { choice in
                            Button {
                                onPick(choice.item)
                                dismiss()
                            } label: {
                                DashboardTargetRow(choice: choice)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .overlay {
                if sections.isEmpty {
                    HAEmptyStateView(description: strings.historyTargetNoTargets) {}
                }
            }
            .searchable(text: $query)
            .navigationTitle(strings.historyTargetAdd)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
        }
    }
}

#Preview {
    DashboardTargetPicker(context: DashboardPanelsPreviewHost().context, excluded: []) { _ in }
}
