import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// A card or a badge to pick: what it is called over how it looks, or over what it does when it cannot be shown
/// beforehand.
struct DashboardCardPickerTile: View {
    private static let previewHeight: CGFloat = 240

    let title: String
    var description: String?
    var card: HADashboardValue?
    var kind = DashboardConfigFormKind.card
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HACard {
                VStack(spacing: .zero) {
                    Text(title)
                        .haFont(.headline)
                        .haThemedText()
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(DesignSystem.Spaces.oneAndHalf)
                    Color.haDivider
                        .frame(height: 1)
                    if let card {
                        preview(card)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxHeight: Self.previewHeight, alignment: .top)
                            .clipped()
                            .padding(DesignSystem.Spaces.two)
                    } else {
                        Text(description ?? "")
                            .haFont(.subheadline)
                            .haTextStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(DesignSystem.Spaces.two)
                    }
                }
            }
            .allowsHitTesting(false)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityHint(description ?? "")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, action)
    }

    @ViewBuilder
    private func preview(_ value: HADashboardValue) -> some View {
        if kind == .badge {
            DashboardBadgePreview(badge: HADashboardParser.badge(from: value))
                .frame(maxWidth: .infinity)
        } else {
            DashboardCardPreview(card: HADashboardParser.card(from: value))
        }
    }
}

#Preview {
    DashboardCardPickerTile(title: "Tile", card: DashboardConfigPreviewCards.tile) {}
        .padding()
        .environmentObject(DashboardPanelsPreviewFixtures.context)
}
