import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// When a card is shown (`hui-card-visibility-editor`): whether it is now, and the conditions. One
/// without any has no `visibility` at all.
struct DashboardConfigVisibilityEditor: View {
    @EnvironmentObject private var context: DashboardContext
    @Binding var value: HADashboardValue

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            DashboardConfigVisibilityStatus(
                conditions: conditions.wrappedValue,
                entityId: entityId,
                states: context.states
            )
            DashboardConfigConditionsList(
                values: conditions,
                entityId: entityId,
                isFilter: false,
                states: context.states
            )
        }
    }

    private var entityId: String? {
        value["entity"]?.stringValue
    }

    private var conditions: Binding<[HADashboardValue]> {
        let field = DashboardAutomationBindings.field($value, "visibility")
        return Binding(
            get: { field.wrappedValue?.arrayValue ?? [] },
            set: { field.wrappedValue = $0.isEmpty ? nil : .array($0) }
        )
    }
}

#Preview {
    NavigationStack {
        DashboardConfigVisibilityEditor(value: .constant(DashboardConfigPreviewCards.tile))
            .padding()
    }
    .dashboardConfigPreview(DashboardConfigPreviewCards.tile)
}
