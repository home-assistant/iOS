import HADashboardUI
import Shared
import SwiftUI

/// Adds something to what the history and activity pages show: an entity, a device, an area or
/// a floor, found by its name. The frontend's "Add target" picker, as a searchable list in
/// sections.
struct NativeTargetPicker: View {
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    let context: DashboardContext
    /// What is picked already, which is not offered again.
    let excluded: Set<HistoryTarget.Item>
    let onPick: (HistoryTarget.Item) -> Void

    var body: some View {
        let words = query.trimmingCharacters(in: .whitespaces)
        let sections = NativeTargetChoice.all(in: context).map { section in
            (section.kind, section.choices.filter { choice in
                !excluded.contains(choice.item) && (
                    words.isEmpty || choice.name.localizedStandardContains(words)
                        || (choice.context?.localizedStandardContains(words) ?? false)
                )
            })
        }.filter { !$0.1.isEmpty }
        NavigationStack {
            List {
                ForEach(sections, id: \.0) { kind, choices in
                    Section(kind.title) {
                        ForEach(choices) { choice in
                            Button {
                                onPick(choice.item)
                                dismiss()
                            } label: {
                                NativeTargetRow(choice: choice)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .overlay {
                if sections.isEmpty {
                    HAEmptyStateView(description: L10n.NativeHome.History.Target.noTargets) {}
                }
            }
            .searchable(text: $query)
            .navigationTitle(L10n.NativeHome.History.Target.add)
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
    NativeTargetPicker(context: NativeHomeViewModel(server: ServerFixture.standard).context, excluded: []) { _ in }
}
