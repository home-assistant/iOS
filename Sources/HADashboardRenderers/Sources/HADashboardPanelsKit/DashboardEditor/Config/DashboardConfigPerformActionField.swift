import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The action a tap performs, in the form the automations have for it. A dashboard names the action by
/// another key than an automation does, and asks for a confirmation of its own.
struct DashboardConfigPerformActionField: View {
    @EnvironmentObject private var editing: DashboardConfigEditing
    let request: DashboardSelectorRequest

    var body: some View {
        editing.services.serviceForm(Binding(
            get: { DashboardConfigPerformAction.service(of: request.value) },
            set: { request.$value.wrappedValue = DashboardConfigPerformAction.applying($0, to: request.value) }
        ))
    }
}

#Preview {
    DashboardConfigPerformActionField(request: DashboardSelectorRequest(
        selector: .unknown(type: "perform_action", options: [:]),
        value: .constant(["action": "perform-action", "perform_action": "light.turn_on"]),
        label: "Perform action"
    ))
    .padding()
    .dashboardConfigPreview(DashboardConfigPreviewCards.tile)
}
