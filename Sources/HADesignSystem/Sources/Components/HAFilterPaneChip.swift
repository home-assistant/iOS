#if !os(watchOS)
import HAIconic
import SwiftUI

/// The chip that opens the sources and filters of a page: "Sources", or "Sources: 3" once some
/// are picked, with a badge counting the filters in use. The SwiftUI counterpart of the
/// frontend's `ha-filter-pane-chip`.
public struct HAFilterPaneChip: View {
    private let label: String
    private let isActive: Bool
    private let badge: Int
    private let action: () -> Void

    private static let cornerRadius: CGFloat = 10
    private static let badgeSize: CGFloat = 16

    /// - Parameters:
    ///   - isActive: whether anything is picked, which tints the chip.
    ///   - badge: how many filters have a selection; none shows no badge.
    public init(_ label: String, isActive: Bool, badge: Int = 0, action: @escaping () -> Void) {
        self.label = label
        self.isActive = isActive
        self.badge = badge
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: DesignSystem.Spaces.one) {
                MaterialDesignIconsImage(icon: .tuneVariantIcon, size: 18)
                Text(label)
            }
            .haChipShape(
                cornerRadius: Self.cornerRadius,
                background: isActive ? .haPrimary.opacity(0.15) : .clear,
                showsOutline: !isActive
            )
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            if badge > 0 {
                Text(String(badge))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(FrontendColors.textPrimaryColor.color)
                    .padding(.horizontal, 4)
                    .frame(minWidth: Self.badgeSize, minHeight: Self.badgeSize)
                    .background(Capsule().fill(Color.haPrimary))
                    .offset(x: 4, y: -4)
            }
        }
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}

#Preview {
    HStack(spacing: DesignSystem.Spaces.two) {
        HAFilterPaneChip("Sources", isActive: false) {}
        HAFilterPaneChip("Sources: 3", isActive: true) {}
        HAFilterPaneChip("Sources: 12", isActive: true, badge: 2) {}
    }
    .padding()
}

extension HAFilterPaneChip: FrontendComponent {
    public static var frontendComponentName: String { "ha-filter-pane-chip" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
