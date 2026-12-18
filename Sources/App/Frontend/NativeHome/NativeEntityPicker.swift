import HADashboardUI
import Shared
import SwiftUI

/// Picks one of the home's entities, by its name or its identifier: what the history and logbook
/// pages add to what they show. The frontend's entity picker, as a searchable list.
struct NativeEntityPicker: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var states: DashboardStateStore
    @State private var query = ""

    private let presenter: DashboardEntityPresenter
    /// The entities already picked, which are not offered again.
    private let excluded: Set<String>
    private let onPick: (String) -> Void

    init(context: DashboardContext, excluded: Set<String>, onPick: @escaping (String) -> Void) {
        self.states = context.states
        self.presenter = context.presenter
        self.excluded = excluded
        self.onPick = onPick
    }

    private struct Choice: Identifiable {
        let id: String
        let name: String
        let icon: MaterialDesignIcons
    }

    private var choices: [Choice] {
        let all = states.all
            .filter { !excluded.contains($0.entityId) }
            .map { entity in
                Choice(
                    id: entity.entityId,
                    name: presenter.name(entityId: entity.entityId, entity: entity),
                    icon: presenter.icon(entityId: entity.entityId, entity: entity)
                )
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        let words = query.trimmingCharacters(in: .whitespaces)
        guard !words.isEmpty else {
            return all
        }
        return all.filter { $0.name.localizedStandardContains(words) || $0.id.localizedStandardContains(words) }
    }

    var body: some View {
        NavigationStack {
            List(choices) { choice in
                Button {
                    onPick(choice.id)
                    dismiss()
                } label: {
                    HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                        MaterialDesignIconsImage(icon: choice.icon, size: 22)
                            .foregroundStyle(.secondary)
                        VStack(alignment: .leading) {
                            Text(choice.name)
                                .foregroundStyle(Color.primary)
                            Text(choice.id)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .searchable(text: $query)
            .navigationTitle(L10n.NativeHome.History.EntityPicker.title)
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
    NativeEntityPicker(context: NativeHomeViewModel(server: ServerFixture.standard).context, excluded: []) { _ in }
}
