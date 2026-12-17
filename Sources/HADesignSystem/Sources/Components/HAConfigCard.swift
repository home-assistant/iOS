#if !os(watchOS)
import SwiftUI

/// A card of a settings screen. On a phone it runs from one edge of the screen to the other
/// with a line over and under it; with room to spare it is a rounded, outlined card. The
/// frontend's `ha-card outlined` in `ha-config-dashboard`, with its `max-width: 600px` rules.
///
/// - Parameter title: A line over the card's content, as the frontend's `.dashboard-alert-title`.
public struct HAConfigCard<Content: View>: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    private let title: String?
    private let content: Content

    public init(title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    public var body: some View {
        let isEdgeToEdge = horizontalSizeClass != .regular
        VStack(alignment: .leading, spacing: .zero) {
            if let title {
                // `.dashboard-alert-title`: `--ha-font-size-l` over the rows.
                Text(title)
                    .font(.system(size: 16))
                    .foregroundStyle(Color(uiColor: .label))
                    .padding([.horizontal, .top], DesignSystem.Spaces.two)
                    .padding(.bottom, DesignSystem.Spaces.one)
                    .accessibilityAddTraits(.isHeader)
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.haCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: isEdgeToEdge ? .zero : DesignSystem.CornerRadius.oneAndHalf))
        .overlay {
            if isEdgeToEdge {
                VStack {
                    line
                    Spacer(minLength: .zero)
                    line
                }
            } else {
                RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.oneAndHalf)
                    .strokeBorder(Color.haDivider, lineWidth: DesignSystem.Border.Width.default)
            }
        }
    }

    private var line: some View {
        Rectangle()
            .fill(Color.haDivider)
            .frame(height: DesignSystem.Border.Width.default)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: DesignSystem.Spaces.three) {
            HAConfigCard {
                HAConfigNavigationList(items: [
                    HAConfigNavigationItem(
                        id: "system",
                        title: "System",
                        description: "Create backups, check logs, or reboot your system",
                        icon: .cogIcon,
                        iconColor: Color(hex: "#301ABE")
                    ),
                ]) { _ in }
            }
            HAConfigCard(title: "Companion app") {
                HAConfigNavigationList(items: [
                    HAConfigNavigationItem(id: "sensors", title: "Sensors", icon: .formatListBulletedIcon),
                ]) { _ in }
            }
        }
    }
    .background(Color.haSecondaryBackground)
}
#endif
