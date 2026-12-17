import SwiftUI

/// The message of a view with nothing in it: the app's side of the frontend's
/// `hui-empty-state-card`.
struct DashboardEmptyStateCardView: View {
    @EnvironmentObject private var context: DashboardContext

    let card: HADashboardEmptyStateCard

    /// `--mdc-icon-size: var(--ha-space-16)`.
    private static let iconSize: CGFloat = 64
    /// `max-width: 640px` of the card's content.
    private static let maxWidth: CGFloat = 640

    var body: some View {
        VStack(spacing: DesignSystem.Spaces.two) {
            if let icon = card.icon {
                MaterialDesignIconsImage(
                    icon: MaterialDesignIcons(serversideValueNamed: icon, fallback: .homeAssistantIcon),
                    size: Self.iconSize
                )
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .accessibilityHidden(true)
            }
            if let title = card.title {
                // `--ha-font-size-xl` at weight 500.
                Text(title)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(Color(uiColor: .label))
                    .accessibilityAddTraits(.isHeader)
            }
            if let content = card.content {
                Text(content)
                    .font(.system(size: 14))
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
            if !card.buttons.isEmpty {
                FlowLayout(spacing: DesignSystem.Spaces.one, centersRows: true) {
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
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: Self.maxWidth)
        .padding(.vertical, DesignSystem.Spaces.four)
        .padding(.horizontal, DesignSystem.Spaces.two)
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
