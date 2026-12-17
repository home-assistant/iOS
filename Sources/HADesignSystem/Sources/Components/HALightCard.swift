#if !os(watchOS)
import HAIconic
import SwiftUI

/// A light as a single large bulb: the icon tinted by the light's own colour, the name beneath, and
/// an overflow control in the corner. The SwiftUI counterpart of the frontend's `hui-light-card`.
///
/// The icon carries the state — bright when on, dim when off, grey when unavailable — which is why
/// the caller passes the colour rather than a boolean.
public struct HALightCard: View {
    private let name: String
    private let icon: MaterialDesignIcons
    private let color: Color
    private let secondary: String?
    private let onTap: (() -> Void)?
    private let onMore: (() -> Void)?
    private let onHold: (() -> Void)?
    private let brightness: Binding<Double>?

    /// - Parameters:
    ///   - secondary: A line under the name, which the frontend uses to say "Unavailable" above
    ///     the entity's name.
    ///   - brightness: 1 to 100, for a light that can be dimmed: the bulb then sits inside a ring
    ///     that sets it, as in the frontend.
    public init(
        name: String,
        icon: MaterialDesignIcons = .lightbulbIcon,
        color: Color = .haWarningColor,
        secondary: String? = nil,
        onTap: (() -> Void)? = nil,
        onMore: (() -> Void)? = nil,
        onHold: (() -> Void)? = nil,
        brightness: Binding<Double>? = nil
    ) {
        self.name = name
        self.icon = icon
        self.color = color
        self.secondary = secondary
        self.onTap = onTap
        self.onMore = onMore
        self.onHold = onHold
        self.brightness = brightness
    }

    private static let ringDiameter: CGFloat = 200

    public var body: some View {
        HACard {
            VStack(spacing: DesignSystem.Spaces.two) {
                if let onMore {
                    Button(action: onMore) {
                        MaterialDesignIconsImage(icon: .dotsVerticalIcon, size: 24)
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .accessibilityLabel(Text(HADesignSystemEnvironment.current.strings.moreInformation))
                }
                if let brightness {
                    HAControlCircularSlider(
                        value: brightness,
                        scale: HACircularSliderScale(min: 1, max: 100, step: 1),
                        diameter: Self.ringDiameter,
                        activeColor: color,
                        label: HADesignSystemEnvironment.current.strings.lightBrightness
                    )
                    .overlay {
                        MaterialDesignIconsImage(icon: icon, size: 100)
                            .foregroundStyle(color)
                            .contentShape(Circle())
                            .onTapGesture { onTap?() }
                            // As in the frontend, it is the bulb that is held.
                            .haHoldAction(onHold)
                            .accessibilityHidden(true)
                    }
                } else {
                    MaterialDesignIconsImage(icon: icon, size: 80)
                        .foregroundStyle(color)
                }
                VStack(spacing: .zero) {
                    if let secondary {
                        Text(secondary)
                            .font(DesignSystem.Font.body)
                    }
                    Text(name)
                        .font(DesignSystem.Font.body)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(DesignSystem.Spaces.two)
        }
        .contentShape(Rectangle())
        .onTapGesture { onTap?() }
        // `.contain` rather than `.combine`: the card holds a More information button, and
        // combining swallows it into the card so it can never be focused on its own.
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(name))
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HALightCard(name: "Bed Light", onMore: {})
        HALightCard(name: "Dining Room", color: .haWarningColor.opacity(0.6), onMore: {})
        HALightCard(name: "Lost Light", color: .haDisabled, secondary: "Unavailable", onMore: {})
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HALightCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-light-card" }
    public static var frontendComponentVersion: String { "2026-12-15" }
}

#endif
