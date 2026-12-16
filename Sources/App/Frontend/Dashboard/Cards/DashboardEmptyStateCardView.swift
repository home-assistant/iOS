import Shared
import SwiftUI

/// The message of a view with nothing in it: the app's side of the frontend's
/// `hui-empty-state-card`.
struct DashboardEmptyStateCardView: View {
    @EnvironmentObject private var context: DashboardContext

    let card: HADashboardEmptyStateCard

    var body: some View {
        HAEmptyStateView(
            icon: card.icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .homeAssistantIcon) },
            heading: card.title,
            description: card.content
        ) {
            ForEach(card.buttons) { button in
                if button.appearance == "filled" {
                    Button(button.text) { context.run(button.tapAction) }
                        .buttonStyle(.primaryButton)
                } else {
                    Button(button.text) { context.run(button.tapAction) }
                        .buttonStyle(.secondaryButton)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    if let card = DashboardPreviewFixtures.card(type: "empty-state", inViewAtPath: "areas-attic"),
       case let .emptyState(emptyState) = card.content {
        DashboardEmptyStateCardView(card: emptyState)
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
