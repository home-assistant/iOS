#if !os(watchOS)
import HAIconic
import SwiftUI

/// One area a vacuum can be sent to: its icon over its name, and where it comes in the order
/// once it is picked. The `.area-card` of the frontend's `ha-more-info-view-vacuum-clean-areas`.
public struct HAMoreInfoVacuumAreaCard: View {
    private let area: HAMoreInfoVacuumArea
    private let order: Int?
    private let onTap: () -> Void

    private static let minHeight: CGFloat = 80
    private static let iconSize: CGFloat = 28
    private static let badgeSize: CGFloat = 20
    private static let badgeInset: CGFloat = 6
    private static let nameMinHeight: CGFloat = 32

    /// - Parameter order: its place in the order the areas were picked in, counted from one.
    ///   `nil` while it is not picked.
    public init(area: HAMoreInfoVacuumArea, order: Int?, onTap: @escaping () -> Void) {
        self.area = area
        self.order = order
        self.onTap = onTap
    }

    public var body: some View {
        Button(action: onTap) {
            VStack(spacing: DesignSystem.Spaces.one) {
                MaterialDesignIconsImage(icon: area.icon, size: Self.iconSize)
                    .foregroundStyle(order == nil ? Color(uiColor: .secondaryLabel) : Color.haPrimary)
                Text(area.name)
                    .font(.system(size: 14))
                    .foregroundStyle(Color(uiColor: .label))
                    .multilineTextAlignment(.center)
                    .frame(minHeight: Self.nameMinHeight)
            }
            // `min-height` is the content's: the padding comes on top of it.
            .frame(maxWidth: .infinity, minHeight: Self.minHeight)
            .padding(DesignSystem.Spaces.oneAndHalf)
            .background {
                // Picked, the card takes a wash of the primary colour.
                Color.haCardBackground
                    .overlay(order == nil ? Color.clear : Color.haPrimary.opacity(0.2))
            }
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf))
            .overlay {
                RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf)
                    .strokeBorder(Color.haDivider, lineWidth: DesignSystem.Border.Width.default)
            }
            .overlay(alignment: .topTrailing) {
                if let order {
                    Text(String(order))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.white)
                        .frame(width: Self.badgeSize, height: Self.badgeSize)
                        .background(Color.haPrimary, in: Circle())
                        .padding(Self.badgeInset)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(order == nil ? [] : .isSelected)
        .accessibilityValue(order.map(String.init) ?? "")
    }
}

#Preview {
    HStack {
        HAMoreInfoVacuumAreaCard(area: HAMoreInfoVacuumArea(id: "kitchen", name: "Kitchen"), order: nil) {}
        HAMoreInfoVacuumAreaCard(
            area: HAMoreInfoVacuumArea(id: "living", name: "Living room", icon: .sofaIcon),
            order: 2
        ) {}
    }
    .padding()
}
#endif
