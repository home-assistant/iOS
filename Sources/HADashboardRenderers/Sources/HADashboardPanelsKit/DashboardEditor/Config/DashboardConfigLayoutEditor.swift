import HADashboardKit
import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The size of a card in the grid of its section (`hui-card-layout-editor`): the one the card
/// recommends, or the user's own number of columns and rows.
struct DashboardConfigLayoutEditor: View {
    @EnvironmentObject private var context: DashboardContext
    @Binding var value: HADashboardValue
    let grid: DashboardConfigGridPlace?
    /// Whether the user asked for a size of their own, before they changed any.
    @State private var isOwnSize = false
    @State private var isPrecise = false

    private var words: DashboardFrontendWords {
        context.strings.form.words
    }

    private var draft: DashboardCardLayoutDraft {
        DashboardCardLayoutDraft(
            config: value.objectValue ?? [:],
            defaults: HADashboardParser.card(from: value).defaultGridOptions,
            sectionSpan: grid?.sectionSpan ?? 1
        )
    }

    var body: some View {
        let draft = draft
        let isCustom = isOwnSize || draft.isCustom
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
            if draft.isUnsupported {
                HAAlertView(words.text("edit_card.layout.no_grid_support"), alertType: .info)
            }
            HASwitchField(
                label: words.text("edit_card.layout.recommended_size"),
                helper: recommended(draft),
                isOn: Binding(get: { !isCustom }, set: { recommends in
                    isOwnSize = !recommends
                    if recommends {
                        isPrecise = false
                        change { $0.useRecommended() }
                    }
                })
            )
            if isCustom {
                size(draft)
            }
        }
    }

    @ViewBuilder
    private func size(_ draft: DashboardCardLayoutDraft) -> some View {
        let steps = DashboardConfigColumnSteps(draft: draft, isPrecise: isPrecise)
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            HANumberInput(
                label: words.text("ui.components.grid-size-picker.columns"),
                value: Binding(get: { Double(draft.columnCount) }, set: { count in
                    if let count {
                        change { $0.setColumns(Int(count)) }
                    }
                }),
                minimum: Double(steps.limits.lowerBound),
                maximum: Double(steps.limits.upperBound),
                step: Double(steps.step),
                isDisabled: draft.columns == .full || steps.limits.count == 1
            )
            if steps.canRound || !steps.isPrecise {
                Button(words.text(
                    "ui.components.grid-size-picker.\(steps.isPrecise ? "exit" : "enter")_precise_mode"
                )) {
                    if steps.isPrecise {
                        change { $0.roundColumns() }
                    }
                    isPrecise = !steps.isPrecise
                }
                .buttonStyle(.haCompact(appearance: .plain))
            }
        }
        HANumberInput(
            label: words.text("ui.components.grid-size-picker.rows"),
            value: Binding(get: { Double(rowCount(draft)) }, set: { count in
                if let count {
                    change { $0.setRows(Int(count)) }
                }
            }),
            minimum: Double(draft.rowLimits.lowerBound),
            maximum: Double(draft.rowLimits.upperBound),
            isDisabled: draft.rows == .auto || draft.rowLimits.count == 1
        )
        HASwitchField(
            label: words.text("edit_card.layout.fit_content"),
            helper: words.text("edit_card.layout.fit_content_helper"),
            isOn: Binding(get: { draft.rows == .auto }, set: { fits in change { $0.setFitsContent(fits) } })
        )
        HASwitchField(
            label: words.text("edit_card.layout.full_width"),
            helper: words.text("edit_card.layout.full_width_helper"),
            isOn: Binding(get: { draft.columns == .full }, set: { full in change { $0.setFullWidth(full) } })
        )
    }

    private func rowCount(_ draft: DashboardCardLayoutDraft) -> Int {
        guard case let .count(count) = draft.rows else {
            return draft.rowLimits.lowerBound
        }
        return min(max(count, draft.rowLimits.lowerBound), draft.rowLimits.upperBound)
    }

    private func recommended(_ draft: DashboardCardLayoutDraft) -> String {
        let picker = "ui.components.grid-size-picker"
        let width = switch draft.recommendedColumns {
        case .full: words.text("\(picker).full_width")
        case let .count(count): words.text("\(picker).columns_value", ["count": String(count)])
        }
        let height = switch draft.recommendedRows {
        case .auto: words.text("\(picker).fit_content")
        case let .count(count): words.text("\(picker).rows_value", ["count": String(count)])
        }
        return words.text("edit_card.layout.size", ["width": width, "height": height])
    }

    private func change(_ change: (inout DashboardCardLayoutDraft) -> Void) {
        var draft = draft
        change(&draft)
        value = .object(draft.config)
    }
}

#Preview {
    DashboardConfigLayoutEditor(
        value: .constant([
            "type": "tile", "entity": "light.ceiling", "grid_options": ["columns": 6, "rows": 2],
        ]),
        grid: DashboardConfigGridPlace(sectionSpan: 1)
    )
    .padding()
    .dashboardConfigPreview(DashboardConfigPreviewCards.tile)
}
