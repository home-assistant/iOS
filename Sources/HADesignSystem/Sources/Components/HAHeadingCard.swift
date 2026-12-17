#if !os(watchOS)
import HAIconic
import SFSafeSymbols
import SwiftUI

/// A section heading that sits in the card grid, optionally with badges alongside. The SwiftUI
/// counterpart of the frontend's `hui-heading-card`.
///
/// Draws no card surface of its own — a heading separates the cards under it rather than being one,
/// which is why this is the one "card" without an ``HACard``.
public struct HAHeadingCard<Badges: View>: View {
    /// The two weights the frontend offers, its `heading_style`.
    public enum Style: String, CaseIterable, Sendable {
        case title
        case subtitle
    }

    private let heading: String
    private let icon: MaterialDesignIcons?
    private let style: Style
    private let onTap: (() -> Void)?
    private let badges: Badges

    public init(
        heading: String,
        icon: MaterialDesignIcons? = nil,
        style: Style = .title,
        onTap: (() -> Void)? = nil,
        @ViewBuilder badges: () -> Badges
    ) {
        self.heading = heading
        self.icon = icon
        self.style = style
        self.onTap = onTap
        self.badges = badges()
    }

    /// `--mdc-icon-size` of the heading's content.
    private static var iconSize: CGFloat { 18 }

    public var body: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            // The icon and the chevron are part of the heading's content, and take its colour:
            // the text colour for a title, the secondary one for a subtitle.
            Group {
                if let icon {
                    MaterialDesignIconsImage(icon: icon, size: Self.iconSize)
                }
                Text(heading)
                    // `--ha-font-size-l` at normal weight for a title, `--ha-font-size-m` at medium
                    // weight for a subtitle: a heading is a label over its cards, not a page title.
                    .font(style == .title ? .system(size: 16) : .system(size: 14, weight: .medium))
                    .lineLimit(1)
                if onTap != nil {
                    // `ha-icon-next` after the title of a heading that goes somewhere.
                    MaterialDesignIconsImage(icon: .chevronRightIcon, size: Self.iconSize)
                        .flipsForRightToLeftLayoutDirection(true)
                        .accessibilityHidden(true)
                }
            }
            .foregroundStyle(style == .title ? Color(uiColor: .label) : Color(uiColor: .secondaryLabel))
            Spacer(minLength: DesignSystem.Spaces.one)
            badges
        }
        // `min-height: 24px`, which a title outgrows: its line is `--ha-line-height-normal` (1.6)
        // of its 16px, where a subtitle's is 1.2 of 14px.
        .frame(minHeight: style == .title ? 25.6 : 24)
        .padding(.horizontal, DesignSystem.Spaces.half)
        .contentShape(Rectangle())
        .onTapGesture { onTap?() }
        .accessibilityAddTraits(onTap == nil ? .isHeader : [.isHeader, .isButton])
    }
}

public extension HAHeadingCard where Badges == EmptyView {
    /// A heading with nothing beside it.
    init(
        heading: String,
        icon: MaterialDesignIcons? = nil,
        style: Style = .title,
        onTap: (() -> Void)? = nil
    ) {
        self.init(heading: heading, icon: icon, style: style, onTap: onTap) { EmptyView() }
    }
}

#Preview {
    VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
        HAHeadingCard(heading: "Living room", icon: .sofaIcon)
        HAHeadingCard(heading: "Upstairs", style: .subtitle)
        HAHeadingCard(heading: "Kitchen", icon: .silverwareForkKnifeIcon) {
            HABadge("21.5 °C", icon: .thermometerIcon)
        }
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HAHeadingCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-heading-card" }
    public static var frontendComponentVersion: String { "2026-12-15" }
}

#endif
