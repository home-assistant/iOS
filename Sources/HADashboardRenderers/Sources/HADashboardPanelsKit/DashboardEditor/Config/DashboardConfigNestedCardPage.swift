import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The editor of a card inside another one, named after its type.
struct DashboardConfigNestedCardPage: View {
    @EnvironmentObject private var environment: DashboardContext
    @Binding var value: HADashboardValue
    let context: DashboardContext

    var body: some View {
        DashboardConfigEditorPage(
            kind: .card,
            value: $value,
            title: DashboardConfigTitle.card(value, words: environment.strings.form.words),
            context: context
        )
    }
}

#Preview {
    NavigationStack {
        DashboardConfigNestedCardPage(
            value: .constant(DashboardConfigPreviewCards.tile),
            context: DashboardPanelsPreviewFixtures.context
        )
    }
    .dashboardConfigPreview(DashboardConfigPreviewCards.stack)
}
