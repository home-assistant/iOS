#if !os(watchOS)
import HAIconic
import SwiftUI

/// The round, tinted icon a tile leads with. The SwiftUI counterpart of the frontend's
/// `ha-tile-icon`.
///
/// The colour comes from the caller, because what it means — the state of a light, a climate mode —
/// is the app's business, not the design system's.
public struct HATileIcon<Badge: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    private let icon: MaterialDesignIcons
    private let color: Color
    private let showsBackground: Bool
    private let image: Image?
    private let imageCornerRadius: CGFloat
    private let badge: Badge

    /// - Parameters:
    ///   - showsBackground: Fills the circle behind the glyph at 20%. The frontend draws it only for
    ///     an interactive icon, so a decorative one is a bare glyph.
    ///   - image: A picture that takes the glyph's place and fills the icon: the entity's own,
    ///     where a tile asks for it.
    ///   - imageCornerRadius: How far the picture's corners are rounded. The frontend makes a
    ///     picture a rounded square (`--ha-picture-border-radius`), not a circle.
    ///   - badge: A small marker pinned to the icon's top trailing corner, e.g. ``HATileBadge``.
    public init(
        icon: MaterialDesignIcons,
        color: Color = .haDisabled,
        showsBackground: Bool = true,
        image: Image? = nil,
        imageCornerRadius: CGFloat = DesignSystem.CornerRadius.oneAndHalf,
        @ViewBuilder badge: () -> Badge
    ) {
        self.icon = icon
        self.color = color
        self.showsBackground = showsBackground
        self.image = image
        self.imageCornerRadius = imageCornerRadius
        self.badge = badge()
    }

    private static var size: CGFloat { 36 }

    public var body: some View {
        Group {
            if let image {
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: Self.size, height: Self.size)
                    .clipShape(RoundedRectangle(cornerRadius: imageCornerRadius))
            } else {
                // The glyph gives way to the next one and the colours turn, whatever redraws the
                // icon: a change of state is never a swap under the eye.
                HAStateGlyph(icon: icon, size: 24, color: color)
                    .frame(width: Self.size, height: Self.size)
                    .background {
                        if showsBackground {
                            Circle().fill(color.opacity(0.2))
                        }
                    }
                    .animation(HAStateTransition.animation(reducesMotion: reducesMotion), value: color)
            }
        }
        .overlay(alignment: .topTrailing) {
            badge
                // Half outside the circle, so it reads as attached to the icon rather than
                // crowding the glyph.
                .offset(x: DesignSystem.Spaces.half, y: -DesignSystem.Spaces.half)
        }
    }
}

public extension HATileIcon where Badge == EmptyView {
    /// An icon with nothing pinned to it.
    init(icon: MaterialDesignIcons, color: Color = .haDisabled, showsBackground: Bool = true) {
        self.init(icon: icon, color: color, showsBackground: showsBackground) { EmptyView() }
    }
}

#Preview {
    HStack(spacing: DesignSystem.Spaces.two) {
        HATileIcon(icon: .lightbulbIcon)
        HATileIcon(icon: .lightbulbOnIcon, color: .haWarningColor)
        HATileIcon(icon: .lightbulbOnIcon, color: .haWarningColor, showsBackground: false)
        HATileIcon(icon: .thermometerIcon, color: .haPrimary) {
            HATileBadge(icon: .alertIcon, color: .haErrorColor)
        }
    }
    .padding()
}

extension HATileIcon: FrontendComponent {
    public static var frontendComponentName: String { "ha-tile-icon" }
    public static var frontendComponentVersion: String { "2026-08-28" }
}

#endif
