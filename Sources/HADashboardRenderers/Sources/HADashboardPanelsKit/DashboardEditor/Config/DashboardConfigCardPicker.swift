import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// Where a new card or badge comes from (`hui-dialog-create-card`, `hui-dialog-create-badge`): the ones
/// suggested for an entity of the home, or every type there is.
struct DashboardConfigCardPicker: View {
    @EnvironmentObject private var editing: DashboardConfigEditing
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var model: DashboardCardPickerModel
    /// The card, and whether it was suggested for an entity, so that it needs no more editing.
    private let onPick: (HADashboardValue, Bool) -> Void

    init(
        context: DashboardContext,
        dashboard: HADashboardValue,
        kind: DashboardConfigFormKind = .card,
        onPick: @escaping (HADashboardValue, Bool) -> Void
    ) {
        self.init(
            model: DashboardCardPickerModel(context: context, dashboard: dashboard, kind: kind),
            onPick: onPick
        )
    }

    init(
        model: @autoclosure @escaping () -> DashboardCardPickerModel,
        onPick: @escaping (HADashboardValue, Bool) -> Void
    ) {
        _model = StateObject(wrappedValue: model())
        self.onPick = onPick
    }

    var body: some View {
        let words = context.strings.form.words
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                HATabGroup(
                    tabs: [
                        HATabItem(
                            id: DashboardCardPickerTab.entity.rawValue,
                            name: model.words(card: "cardpicker.by_entity", badge: "badge_picker.by_entity")
                        ),
                        HATabItem(
                            id: DashboardCardPickerTab.card.rawValue,
                            name: model.words(card: "cardpicker.by_card", badge: "badge_picker.by_badge")
                        ),
                    ],
                    selection: $model.tab
                )
                switch model.shownTab {
                case .entity: DashboardCardPickerEntities(model: model) { onPick($0, true) }
                case .card where model.kind == .badge:
                    DashboardBadgePickerTypes(model: model) { onPick($0, false) }
                case .card: DashboardCardPickerTypes(model: model) { onPick($0, false) }
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
        .scrollDismissesKeyboard(.interactively)
        .searchable(
            text: $model.search,
            prompt: model.shownTab == .entity
                ? words.text("cardpicker.search_entities")
                : model.words(card: "edit_card.search_cards", badge: "ui.common.search")
        )
        .navigationTitle(model.words(card: "edit_card.pick_card", badge: "edit_badge.pick_badge"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if let copied = editing.clipboard[model.kind == .badge ? .badge : .card] {
                    Button {
                        onPick(copied, false)
                    } label: {
                        Label(
                            model.words(card: "cardpicker.paste_card", badge: "badge_picker.paste_badge"),
                            systemSymbol: .docOnClipboard
                        )
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardConfigCardPicker(context: DashboardPanelsPreviewFixtures.context, dashboard: .null) { _, _ in }
    }
    .dashboardConfigPreview([:])
}
