#if !os(watchOS)
import HAIconic
import SwiftUI

/// A small pill button at the trailing edge of a section heading, such as the "On" that turns a
/// room's lights off. The SwiftUI counterpart of the frontend's `hui-button-heading-badge`.
///
/// Distinct from ``HAHeadingBadge``, which reads an entity's state and is plain text: this one is a
/// control, and looks like one.
public struct HAHeadingButtonBadge: View {
    private let text: String?
    private let icon: MaterialDesignIcons?
    private let color: Color?
    private let label: String?
    private let action: () -> Void

    /// - Parameters:
    ///   - color: Tints the icon and the text and fills the pill at 20%, the frontend's `colored`
    ///     button. Without one the pill is the neutral control fill.
    ///   - label: What the button says to assistive technology when its text alone is not enough.
    public init(
        text: String? = nil,
        icon: MaterialDesignIcons? = nil,
        color: Color? = nil,
        label: String? = nil,
        action: @escaping () -> Void
    ) {
        self.text = text
        self.icon = icon
        self.color = color
        self.label = label
        self.action = action
    }

    /// `--ha-heading-badge-size`.
    private static var height: CGFloat { 26 }
    /// `--ha-heading-badge-icon-size`.
    private static var iconSize: CGFloat { 16 }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: .zero) {
                if let icon {
                    MaterialDesignIconsImage(icon: icon, size: Self.iconSize)
                }
                if let text {
                    Text(text)
                        .font(.system(size: 12, weight: .medium))
                        .lineLimit(1)
                        .padding(.horizontal, DesignSystem.Spaces.half)
                }
            }
            .foregroundStyle(color ?? Color(uiColor: .label))
            .padding(.horizontal, text == nil ? .zero : DesignSystem.Spaces.one)
            .frame(minWidth: Self.height, minHeight: Self.height)
            .background((color ?? Color.haDisabled).opacity(0.2), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(optional: label ?? text)
    }
}

#Preview {
    VStack(alignment: .trailing, spacing: DesignSystem.Spaces.two) {
        HAHeadingButtonBadge(text: "On", icon: .powerIcon, color: .haWarningColor) {}
        HAHeadingButtonBadge(text: "Off", icon: .powerIcon) {}
        HAHeadingButtonBadge(text: "Assign area", icon: .homePlusIcon) {}
        HAHeadingButtonBadge(icon: .pencilIcon, label: "Edit") {}
    }
    .padding()
}

extension HAHeadingButtonBadge: FrontendComponent {
    public static var frontendComponentName: String { "hui-button-heading-badge" }
    public static var frontendComponentVersion: String { "2026-12-15" }
}
#endif
