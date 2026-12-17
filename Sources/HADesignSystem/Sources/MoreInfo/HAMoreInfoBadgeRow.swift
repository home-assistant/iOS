#if !os(watchOS)
import HAIconic
import SwiftUI

/// An entity's row at the top of its details when its control says everything there is to say:
/// the entity's badge, then the control across the rest of the row. The SwiftUI counterpart of
/// the frontend's `state-card-select` and `state-card-text`, which put a `state-badge` beside a
/// menu or a field that carries the entity's name itself.
public struct HAMoreInfoBadgeRow<Content: View>: View {
    private let icon: MaterialDesignIcons
    private let color: Color
    private let content: Content

    public init(icon: MaterialDesignIcons, color: Color = .haPrimary, @ViewBuilder content: () -> Content) {
        self.icon = icon
        self.color = color
        self.content = content()
    }

    /// `state-badge`: a 24-point icon in a 40-point square.
    private static var badgeSize: CGFloat { 40 }

    public var body: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            MaterialDesignIconsImage(icon: icon, size: 24)
                .foregroundStyle(color)
                .frame(width: Self.badgeSize, height: Self.badgeSize)
                .accessibilityHidden(true)
            content
                .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    HAMoreInfoBadgeRow(icon: .formatListBulletedIcon) {
        HAControlSelectMenu(
            label: "Speed",
            options: [.init(id: "slow", label: "Slow"), .init(id: "fast", label: "Fast")],
            selection: .constant("fast"),
            hidesLabel: true,
            showsArrow: true
        )
    }
    .padding()
}

extension HAMoreInfoBadgeRow: FrontendComponent {
    public static var frontendComponentName: String { "state-card-select" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
