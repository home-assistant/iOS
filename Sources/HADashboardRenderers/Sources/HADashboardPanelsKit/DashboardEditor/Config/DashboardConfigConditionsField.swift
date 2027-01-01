import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The conditions a form asks for: those a conditional card shows its card on, or the filter of the
/// entities a card lists.
struct DashboardConfigConditionsField: View {
    @EnvironmentObject private var context: DashboardContext
    let request: DashboardSelectorRequest
    let isFilter: Bool

    var body: some View {
        DashboardConfigConditionsList(
            title: request.label,
            values: request.list,
            entityId: request.fieldContext["entity"]?.stringValue,
            isFilter: isFilter || request.fieldContext[DashboardConditionConversion.filterKey]?.boolValue == true,
            states: context.states
        )
    }
}

#Preview {
    NavigationStack {
        DashboardConfigConditionsField(
            request: DashboardSelectorRequest(
                selector: .uiCondition(options: [:]),
                value: .constant(DashboardConfigPreviewCards.conditional["conditions"]),
                label: "Conditions"
            ),
            isFilter: false
        )
        .padding()
    }
    .dashboardConfigPreview(DashboardConfigPreviewCards.conditional)
}
