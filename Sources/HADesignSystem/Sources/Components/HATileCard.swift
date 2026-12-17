#if !os(watchOS)
import HAIconic
import SwiftUI

/// The dashboard's tile: an icon, a name and a state on a card, optionally with controls under it.
/// The SwiftUI counterpart of the frontend's `hui-tile-card` and its `ha-tile-container`.
///
/// Not to be confused with `WidgetTileView`, which draws the Home Screen widget's tiles at widget
/// sizes from a `WidgetTileModel`. This one is the dashboard card.
///
/// It takes plain values rather than an entity, in the same way the widget components do — mapping a
/// state onto an icon, a colour and two strings is the app's job.
public struct HATileCard<Features: View>: View {
    private let icon: MaterialDesignIcons
    private let color: Color
    private let primary: String
    private let secondary: String?
    private let vertical: Bool
    private let isActive: Bool
    private let onTap: (() -> Void)?
    private let onIconTap: (() -> Void)?
    private let onHold: (() -> Void)?
    private let showsIconBackground: Bool
    private let badge: HATileBadge?
    private let image: Image?
    private let imageCornerRadius: CGFloat
    private let inlineFeature: AnyView?
    private let features: Features
    @Environment(\.haCardFillsHeight) private var fillsHeight

    /// - Parameters:
    ///   - isActive: Lets the tile's colour through to the icon. Inactive, the icon falls back to
    ///     the disabled grey and `color` is ignored. The card itself is *not* tinted: checked
    ///     against the rendered `hui-tile-card`, whose `active` class only redirects `--tile-color`
    ///     at `ha-tile-icon`, leaving the card white.
    ///   - onIconTap: What a tap on the icon alone does, the frontend's `icon_tap_action`: on a
    ///     light the icon toggles while the rest of the tile opens its details. Without one the
    ///     icon is part of the tile and a tap on it is the tile's.
    ///   - onHold: What holding the tile does, the frontend's `hold_action`. Without one a hold is
    ///     left to whatever the tile is in: a menu of the system's, for one.
    ///   - showsIconBackground: Fills the circle behind the icon. The frontend draws it only for
    ///     an icon that takes taps of its own, so a tile whose icon is decoration (a summary, an
    ///     area) passes `false`.
    ///   - badge: A small marker on the icon's corner: what a thermostat is doing, whether a
    ///     person is home.
    ///   - image: The entity's picture, in place of the icon: the frontend's
    ///     `show_entity_picture`.
    ///   - imageCornerRadius: How far the picture's corners are rounded.
    ///   - inlineFeature: A control drawn beside the name instead of under it, in the trailing
    ///     half of a wide tile: the frontend's `features_position: inline`. Erased, so that a tile
    ///     without one keeps the type it had.
    ///   - features: Controls drawn under the tile's row, e.g. a slider or a mode select.
    public init(
        icon: MaterialDesignIcons,
        color: Color = .haDisabled,
        primary: String,
        secondary: String? = nil,
        vertical: Bool = false,
        isActive: Bool = false,
        onTap: (() -> Void)? = nil,
        onIconTap: (() -> Void)? = nil,
        onHold: (() -> Void)? = nil,
        showsIconBackground: Bool = true,
        badge: HATileBadge? = nil,
        image: Image? = nil,
        imageCornerRadius: CGFloat = DesignSystem.CornerRadius.oneAndHalf,
        inlineFeature: AnyView? = nil,
        @ViewBuilder features: () -> Features
    ) {
        self.icon = icon
        self.color = color
        self.primary = primary
        self.secondary = secondary
        self.vertical = vertical
        self.isActive = isActive
        self.onTap = onTap
        self.onIconTap = onIconTap
        self.onHold = onHold
        self.showsIconBackground = showsIconBackground
        self.badge = badge
        self.image = image
        self.imageCornerRadius = imageCornerRadius
        self.inlineFeature = inlineFeature
        self.features = features()
    }

    /// `--row-height`, the height a tile's icon-and-text row reserves so a grid of tiles lines up.
    private static var rowHeight: CGFloat { 56 }

    /// `--tile-color`: the entity's colour when it is on, the disabled grey when it is not.
    private var iconColor: Color {
        isActive ? color : .haDisabled
    }

    /// The icon only takes taps of its own when it has something of its own to do with them.
    private var iconGestureMask: GestureMask {
        onIconTap == nil ? .subviews : .all
    }

    public var body: some View {
        HACard {
            VStack(spacing: .zero) {
                // Written out per axis rather than swapped with `AnyLayout`: erased behind one, the
                // row reports its ideal height as if it were the horizontal arrangement, and a
                // vertical tile then overflows the 56pt minimum instead of growing past it.
                Group {
                    if vertical {
                        VStack(spacing: DesignSystem.Spaces.one) {
                            HATileIcon(
                                icon: icon,
                                color: iconColor,
                                showsBackground: showsIconBackground,
                                image: image,
                                imageCornerRadius: imageCornerRadius
                            ) {
                                badge
                            }
                            .highPriorityGesture(TapGesture().onEnded { onIconTap?() }, including: iconGestureMask)
                            HATileInfo(primary: primary, secondary: secondary, alignment: .center)
                        }
                        // Given more height than it needs (two grid rows), a vertical tile sits in
                        // the middle of it, as `ha-tile-container` centers its column.
                        .frame(maxWidth: .infinity, maxHeight: fillsHeight ? .infinity : nil)
                    } else {
                        HStack(spacing: DesignSystem.Spaces.oneAndMicro) {
                            HATileIcon(
                                icon: icon,
                                color: iconColor,
                                showsBackground: showsIconBackground,
                                image: image,
                                imageCornerRadius: imageCornerRadius
                            ) {
                                badge
                            }
                            .highPriorityGesture(TapGesture().onEnded { onIconTap?() }, including: iconGestureMask)
                            HATileInfo(primary: primary, secondary: secondary, alignment: .leading)
                        }
                        // With a feature beside it, the icon and the name keep to the leading
                        // half of the row between them.
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .modifier(LeadingHalf(isOn: inlineFeature != nil))
                    }
                }
                .padding(.horizontal, DesignSystem.Spaces.oneAndMicro)
                .padding(.vertical, vertical ? DesignSystem.Spaces.oneAndMicro : .zero)
                // Only the horizontal row needs the floor, and only it can be shorter than one:
                // an icon is 36pt against a 56pt row. A minimum-only flexible frame resolves to its
                // minimum when the height proposal is zero, which would cap the vertical tile —
                // taller than 56pt by construction — and leave its content hanging out of the card.
                // Given more height than that (a tile with features has a row for each), the row
                // takes what the features leave and sits in the middle of it, which puts the
                // features at the bottom of the card, 12pt from its edge, as in the frontend.
                .frame(minHeight: vertical ? nil : Self.rowHeight, maxHeight: fillsHeight ? .infinity : nil)
                // The tap target and the combined accessibility element cover the icon and info
                // only. `features` holds interactive controls — sliders, selects, buttons — and
                // combining them into the tile would leave them unfocusable and put the tile's
                // button trait in competition with theirs.
                .contentShape(Rectangle())
                .onTapGesture { onTap?() }
                .haHoldAction(onHold)
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(onTap == nil ? [] : .isButton)
                // The trailing half of the row, over the name's own: two equal halves, less the
                // card's inset, as `width: calc(50% - …)` gives the frontend's.
                .overlay(alignment: .trailing) {
                    if let inlineFeature {
                        GeometryReader { proxy in
                            inlineFeature
                                .frame(width: max(proxy.size.width / 2 - DesignSystem.Spaces.oneAndHalf, 0))
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                                .padding(.trailing, DesignSystem.Spaces.oneAndHalf)
                        }
                    }
                }
                features
                    .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                    .padding(.bottom, DesignSystem.Spaces.oneAndHalf)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

/// Keeps a view to the leading half of the width it is offered, when asked to.
private struct LeadingHalf: ViewModifier {
    let isOn: Bool

    func body(content: Content) -> some View {
        if isOn {
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                content
                Color.clear
                    .frame(maxWidth: .infinity, maxHeight: 1)
            }
        } else {
            content
        }
    }
}

public extension HATileCard where Features == EmptyView {
    /// A tile with no controls under it.
    init(
        icon: MaterialDesignIcons,
        color: Color = .haDisabled,
        primary: String,
        secondary: String? = nil,
        vertical: Bool = false,
        isActive: Bool = false,
        onTap: (() -> Void)? = nil,
        onIconTap: (() -> Void)? = nil,
        showsIconBackground: Bool = true
    ) {
        self.init(
            icon: icon,
            color: color,
            primary: primary,
            secondary: secondary,
            vertical: vertical,
            isActive: isActive,
            onTap: onTap,
            onIconTap: onIconTap,
            showsIconBackground: showsIconBackground,
            features: { EmptyView() }
        )
    }
}

#Preview("Horizontal") {
    VStack(spacing: DesignSystem.Spaces.one) {
        HATileCard(icon: .lightbulbIcon, primary: "Ceiling light", secondary: "Off")
        HATileCard(
            icon: .lightbulbOnIcon,
            color: .haWarningColor,
            primary: "Ceiling light",
            secondary: "On · 60%",
            isActive: true
        )
        HATileCard(
            icon: .lightbulbOnIcon,
            color: .haWarningColor,
            primary: "Ceiling light",
            secondary: "On · 60%",
            isActive: true
        ) {
            HAControlSlider(value: .constant(60))
        }
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

#Preview("Vertical") {
    HStack(spacing: DesignSystem.Spaces.one) {
        HATileCard(icon: .lightbulbIcon, primary: "Ceiling", secondary: "Off", vertical: true)
        HATileCard(
            icon: .thermometerIcon,
            color: .haPrimary,
            primary: "Thermostat",
            secondary: "21 °C",
            vertical: true,
            isActive: true
        )
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HATileCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-tile-card" }
    public static var frontendComponentVersion: String { "2026-08-28" }
}

#endif
