import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The card picker as a page of the dialog, for a card inside another one. It goes back once a card
/// is picked.
struct DashboardConfigCardPickerPage: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var editing: DashboardConfigEditing
    @EnvironmentObject private var context: DashboardContext
    let onPick: (HADashboardValue) -> Void

    var body: some View {
        DashboardConfigCardPicker(context: context, dashboard: editing.dashboard) { card, _ in
            onPick(card)
            dismiss()
        }
    }
}

#Preview {
    NavigationStack {
        DashboardConfigCardPickerPage { _ in }
    }
    .dashboardConfigPreview([:])
}
