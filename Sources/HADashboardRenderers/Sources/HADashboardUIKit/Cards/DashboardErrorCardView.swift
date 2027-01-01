import SwiftUI

/// The `error` card: what the frontend shows in place of a card it could not build, its error on
/// the card washed in the severity's colour. The app's side of `hui-error-card`. Only an
/// administrator, who can fix it, reads what went wrong; anyone else sees the icon.
struct DashboardErrorCardView: View {
    @EnvironmentObject private var context: DashboardContext
    let card: HADashboardErrorCard

    var body: some View {
        let isWarning = card.severity == .warning
        HAErrorCard(
            title: card
                .error ?? (isWarning ? context.strings.configurationWarning : context.strings.configurationError),
            severity: isWarning ? .warning : .error,
            // Shown when there is nobody to ask, as the frontend does before it knows the user.
            showsTitle: context.hass.user?.isAdmin ?? true
        )
    }
}

#Preview {
    VStack {
        DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: error\nerror: No card type configured"))
        DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: error\nseverity: warning"))
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
