import SwiftUI

/// Stands in for a card the app cannot draw natively yet, so the user sees that something is
/// missing and what it is, rather than a dashboard with a hole in it.
struct DashboardUnsupportedCardView: View {
    @EnvironmentObject private var context: DashboardContext

    /// The card's `type`, as its configuration writes it.
    let type: String

    var body: some View {
        HACardPlaceholder(
            title: context.strings.cardNotAvailable,
            message: context.strings.cardNotAvailableMessage(type)
        )
    }
}

#Preview {
    DashboardUnsupportedCardView(type: "custom:mushroom-light-card")
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
