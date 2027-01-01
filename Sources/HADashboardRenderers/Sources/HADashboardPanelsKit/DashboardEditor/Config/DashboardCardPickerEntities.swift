import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The entities of the home by floor, area and device (`hui-suggestion-picker`), and the cards for the
/// one that is picked.
struct DashboardCardPickerEntities: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var model: DashboardCardPickerModel
    let onPick: (HADashboardValue) -> Void

    private var words: DashboardFrontendWords {
        context.strings.form.words
    }

    var body: some View {
        if let entityId = model.entityId {
            picked(entityId)
        } else if !model.entitySearch.isEmpty {
            found
        } else {
            branch(words.text("cardpicker.home"), model.tree.home)
            branch(words.text("cardpicker.unassigned"), model.tree.unassigned)
        }
    }

    @ViewBuilder
    private func branch(_ title: String, _ nodes: [DashboardEntityTree.Node]) -> some View {
        if !nodes.isEmpty {
            Text(title)
                .haFont(.subheadline)
                .haTextStyle(.secondary)
                .accessibilityAddTraits(.isHeader)
            HAGroupedList {
                LazyVStack(spacing: 1) {
                    ForEach(model.rows(nodes)) { row in
                        DashboardCardPickerTreeRow(
                            row: row,
                            isExpanded: row.node.children.isEmpty ? nil : model.isExpanded(row.node.id)
                        ) {
                            if let entityId = row.node.entityId {
                                model.entityId = entityId
                            } else {
                                model.toggle(row.node.id)
                            }
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var found: some View {
        let entries = model.tree.matching(model.entitySearch)
        if entries.isEmpty {
            HAEmptyStateView(
                heading: words.text("cardpicker.no_search_results_title"),
                description: words.text("cardpicker.no_search_results_description")
            )
            .frame(maxWidth: .infinity)
        } else {
            HAGroupedList {
                LazyVStack(spacing: 1) {
                    ForEach(entries) { entry in
                        DashboardCardPickerEntityRow(entry: entry) {
                            hideKeyboard()
                            model.entityId = entry.id
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func picked(_ entityId: String) -> some View {
        Text(model.words(card: "cardpicker.selected_entity", badge: "badge_picker.selected_entity"))
            .haFont(.subheadline)
            .haTextStyle(.secondary)
        HAGroupedList {
            HAListItemBase {
                HAListItemText(headline: context.entityName(entityId), supportingText: entityId)
            } start: {
                HAListItemIcon(icon: context.presenter.icon(
                    entityId: entityId,
                    entity: context.states.entity(entityId)
                ))
            } end: {
                HAIconButton(icon: .closeIcon, label: words.text("ui.common.clear")) {
                    model.entityId = nil
                }
            }
            .background(Color.haCardBackground)
        }
        Text(model.words(card: "cardpicker.suggestions_title", badge: "badge_picker.suggestions_title"))
            .haFont(.subheadline)
            .haTextStyle(.secondary)
            .accessibilityAddTraits(.isHeader)
        DashboardCardPickerGrid {
            ForEach(model.suggestions) { suggestion in
                let title = suggestion.title(words: words)
                DashboardCardPickerTile(title: title, card: .object(suggestion.config), kind: model.kind) {
                    onPick(.object(suggestion.config))
                }
            }
        }
        VStack(spacing: DesignSystem.Spaces.one) {
            Text(model.words(card: "cardpicker.not_found", badge: "badge_picker.not_found"))
                .haFont(.subheadline)
                .haTextStyle(.secondary)
            Button(model.words(card: "cardpicker.browse_cards", badge: "badge_picker.browse_badges")) {
                model.tab = DashboardCardPickerTab.card.rawValue
            }
            .buttonStyle(.haCompact(appearance: .plain))
        }
        .frame(maxWidth: .infinity)
    }

    /// The search keeps its text, for the way back, but its keyboard would cover the suggestions.
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

#Preview {
    ScrollView {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            DashboardCardPickerEntities(model: DashboardCardPickerModel(
                context: DashboardPanelsPreviewFixtures.context,
                dashboard: .null
            )) { _ in }
        }
        .padding()
    }
    .dashboardConfigPreview([:])
}
