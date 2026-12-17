import SwiftUI

/// What stands where a card feature would be while the app has no native control for it: its
/// type, in the room the control would take. A tap says so in full.
struct DashboardUnsupportedFeatureView: View {
    @EnvironmentObject private var context: DashboardContext

    /// The feature's `type`, as its configuration writes it.
    let type: String

    var body: some View {
        Button {
            context.perform(.unsupportedFeature(type: type))
        } label: {
            HStack(spacing: DesignSystem.Spaces.one) {
                MaterialDesignIconsImage(icon: .hammerWrenchIcon, size: 16)
                Text(type)
                    .font(.system(size: 12, weight: .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(.secondary)
            .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
            .frame(maxWidth: .infinity, minHeight: DashboardCardFeaturesView.height)
            .background(Color.haNeutralQuietFill)
            .clipShape(RoundedRectangle(cornerRadius: DashboardCardFeaturesView.cornerRadius))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(context.strings.featureNotAvailable(type))
    }
}

#Preview {
    DashboardUnsupportedFeatureView(type: "climate-hvac-modes")
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
