import SwiftUI

/// A stretch of time by its name: `ha-selector-period`. One the names do not cover is written as
/// it is stored.
struct DashboardPeriodField: View {
    @EnvironmentObject private var context: DashboardContext
    let request: DashboardSelectorRequest
    let options: [String]

    var body: some View {
        let words = context.strings.form.words
        let picked = DashboardPeriodName(value: request.value)
        if picked == .unknown {
            DashboardJSONField(
                label: request.label,
                helper: request.helper,
                value: request.$value,
                isRequired: request.isRequired,
                isDisabled: request.isDisabled
            )
        } else {
            let offered = offered(with: picked)
            DashboardFieldStack(spacing: DesignSystem.Spaces.half) {
                HASelect(
                    label: request.markedLabel,
                    options: offered.map {
                        HASelectOption(
                            id: $0,
                            title: words.text("ui.components.selectors.period.periods.\($0.rawValue)")
                        )
                    },
                    selection: Binding(get: { picked }, set: { request.$value.wrappedValue = $0.value })
                )
                .disabled(request.isDisabled)
                if let helper = request.helper {
                    HAInputHelperText(helper)
                }
            }
        }
    }

    /// The names offered, and the one that is set though it is not among them.
    private func offered(with picked: DashboardPeriodName) -> [DashboardPeriodName] {
        let offered = options.isEmpty
            ? DashboardPeriodName.allCases.filter { $0 != .none && $0 != .unknown }
            : options.compactMap(DashboardPeriodName.init(rawValue:))
        return offered.contains(picked) ? offered : offered + [picked]
    }
}

#Preview {
    DashboardPeriodField(
        request: DashboardSelectorRequest(
            selector: .period(options: ["today", "yesterday"]),
            value: .constant(["calendar": ["period": "day"]]),
            label: "Period"
        ),
        options: ["today", "yesterday"]
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
