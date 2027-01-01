import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// How many sections of a view go beside each other at most (`hui-view-editor`): one of the usual
/// numbers, or another one that is typed.
struct DashboardConfigMaxColumnsField: View {
    @EnvironmentObject private var context: DashboardContext
    let request: DashboardSelectorRequest
    /// Whether another number is to be typed, although the one there is so far is among the usual ones.
    @State private var isCustom = false

    private static let usual = 1 ... 4
    /// The choice that is no number.
    private static let customId = "custom"

    var body: some View {
        let words = context.strings.form.words
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            HAPickerField(
                label: request.label,
                value: showsCustom ? Self.customId : String(columns),
                items: Self.usual.map { count in
                    let key = count == HADashboardView.defaultMaxColumns ? "option_default" : "option"
                    return HAPickerItem(
                        id: String(count),
                        primary: words.text("edit_view.max_columns_\(key)", ["count": String(count)])
                    )
                } + [HAPickerItem(id: Self.customId, primary: words.text("edit_view.max_columns_custom_option"))],
                helper: request.helper,
                isRequired: true,
                isDisabled: request.isDisabled
            ) { choice in
                isCustom = choice == Self.customId
                if let count = choice.flatMap(Double.init) {
                    request.$value.wrappedValue = .number(count)
                }
            }
            if showsCustom {
                HANumberInput(
                    label: words.text("edit_view.max_columns_custom"),
                    value: Binding(
                        get: { Double(columns) },
                        set: { count in
                            if let count, count >= 1 {
                                request.$value.wrappedValue = .number(count)
                            }
                        }
                    ),
                    mode: .box,
                    minimum: 1,
                    isDisabled: request.isDisabled
                )
            }
        }
    }

    private var columns: Int {
        request.value?.intValue ?? HADashboardView.defaultMaxColumns
    }

    private var showsCustom: Bool {
        isCustom || !Self.usual.contains(columns)
    }
}

#Preview {
    DashboardConfigMaxColumnsField(request: DashboardSelectorRequest(
        selector: .unknown(type: "dashboard_max_columns", options: [:]),
        value: .constant(6),
        label: "Maximum number of sections wide"
    ))
    .padding()
    .dashboardConfigPreview([:])
}
