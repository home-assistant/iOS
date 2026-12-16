import SwiftUI

/// Stands in for a card the app cannot draw natively yet, so the user sees that something is
/// missing and what it is, rather than a dashboard with a hole in it.
struct DashboardUnsupportedCardView: View {
    @EnvironmentObject private var context: DashboardContext

    /// The card's `type`, as its configuration writes it.
    let type: String

    var body: some View {
        HACard {
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                MaterialDesignIconsImage(icon: .alertCircleOutlineIcon, size: 24)
                    .foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                    Text(context.strings.cardNotAvailable)
                        .font(DesignSystem.Font.subheadline.weight(.medium))
                    Text(context.strings.cardNotAvailableMessage(type))
                        .font(DesignSystem.Font.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(DesignSystem.Spaces.oneAndHalf)
        }
    }
}

#Preview {
    DashboardUnsupportedCardView(type: "custom:mushroom-light-card")
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
