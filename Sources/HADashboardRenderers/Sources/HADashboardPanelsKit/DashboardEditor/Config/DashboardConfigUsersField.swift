import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The people a condition is about (`ha-card-condition-user`), of those who can sign in.
struct DashboardConfigUsersField: View {
    @EnvironmentObject private var editing: DashboardConfigEditing
    let request: DashboardSelectorRequest
    @State private var users: [ConfigUser] = []

    var body: some View {
        let selected = request.value?.stringArrayValue ?? []
        // Somebody who is gone, or who the server does not tell of, stays until they are unchecked.
        let missing = selected.filter { id in !users.contains { $0.id == id } }
        HACheckboxList(
            label: request.label,
            options: users.map { HAChoiceOption(id: $0.id, label: $0.name ?? $0.username ?? $0.id) }
                + missing.map { HAChoiceOption(id: $0, label: $0) },
            selection: Binding(
                get: { selected },
                set: { request.$value.wrappedValue = HADashboardValue($0) }
            ),
            isDisabled: request.isDisabled
        )
        .task {
            users = await editing.services.users()
        }
    }
}

#Preview {
    DashboardConfigUsersField(request: DashboardSelectorRequest(
        selector: .unknown(type: "dashboard_users", options: [:]),
        value: .constant(["a1"]),
        label: "User"
    ))
    .padding()
    .dashboardConfigPreview(DashboardConfigPreviewCards.tile)
}
