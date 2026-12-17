#if !os(watchOS)
import HAIconic
import SwiftUI

/// What is playing, with transport controls. The SwiftUI counterpart of the frontend's
/// `hui-media-control-card`.
///
/// The card is a flat block of colour with the artwork as a **square on the trailing edge**,
/// faded into the block by a gradient, not a full-bleed image behind everything. That is the
/// frontend's `.color-block` / `.image` / `.color-gradient` layering, and it is what keeps the
/// title legible whatever the cover art looks like.
///
/// The block's colour and the text's come from the artwork (``ArtworkPalette``), as in the
/// frontend. Without one the block is the primary colour and the text is white.
public struct HAMediaControlCard: View {
    /// `padding: 16px` of `.player`.
    private static let padding = DesignSystem.Spaces.two
    /// A button's box and its icon: `--ha-icon-button-size` and `--mdc-icon-size`.
    private static let controlSize: CGFloat = 44
    private static let controlIconSize: CGFloat = 30
    /// The same for play, pause and stop.
    private static let transportSize: CGFloat = 56
    private static let transportIconSize: CGFloat = 40
    /// The buttons on the trailing side (browse, group) are plain icon buttons.
    private static let trailingSize: CGFloat = 48
    private static let trailingIconSize: CGFloat = 24
    /// `--track-size` of the progress bar.
    private static let trackHeight: CGFloat = 8

    private let name: String
    private let icon: MaterialDesignIcons
    private let title: String?
    private let subtitle: String?
    private let artwork: Image?
    private let placeholder: Image?
    private let palette: ArtworkPalette?
    private let isOff: Bool
    private let controls: [HAMediaControl]
    private let trailingControls: [HAMediaControl]
    private let progress: Double?
    private let onSeek: ((Double) -> Void)?
    private let onMore: (() -> Void)?

    /// - Parameters:
    ///   - title: What is playing. Scrolls no further than its line.
    ///   - subtitle: The line under the title: the artist, the show, the app.
    ///   - artwork: The picture of what is playing, drawn as a square on the trailing edge.
    ///   - placeholder: What takes the trailing half of a card without artwork: the frontend's
    ///     `card_media_player_bg.png`.
    ///   - palette: The colours taken from the artwork. `nil` is the primary colour under white.
    ///   - isOff: The player is off or cannot be reached: the card loses its colour and artwork.
    ///   - controls: The buttons under the title, leading.
    ///   - trailingControls: The buttons on the trailing side of the same row.
    ///   - progress: How far through, 0…1. `nil` hides the bar, as the frontend does for a player
    ///     that gives no duration.
    ///   - onSeek: Called with a position, 0…1, when the bar is tapped. `nil` for a player that
    ///     cannot seek.
    public init(
        name: String,
        icon: MaterialDesignIcons = .speakerIcon,
        title: String? = nil,
        subtitle: String? = nil,
        artwork: Image? = nil,
        placeholder: Image? = nil,
        palette: ArtworkPalette? = nil,
        isOff: Bool = false,
        controls: [HAMediaControl] = [],
        trailingControls: [HAMediaControl] = [],
        progress: Double? = nil,
        onSeek: ((Double) -> Void)? = nil,
        onMore: (() -> Void)? = nil
    ) {
        self.name = name
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.artwork = artwork
        self.placeholder = placeholder
        self.palette = palette
        self.isOff = isOff
        self.controls = controls
        self.trailingControls = trailingControls
        self.progress = progress
        self.onSeek = onSeek
        self.onMore = onMore
    }

    /// `--primary-color` until the artwork gives one.
    private var blockColor: Color {
        palette?.background ?? .haPrimary
    }

    /// `--text-primary-color` until the artwork gives one.
    private var foreground: Color {
        palette?.foreground ?? .white
    }

    private var hasArtwork: Bool {
        artwork != nil && !isOff
    }

    private var hasControls: Bool {
        !controls.isEmpty || !trailingControls.isEmpty
    }

    private var hasMedia: Bool {
        title != nil || subtitle != nil || hasControls
    }

    public var body: some View {
        HACard {
            content
                .foregroundStyle(foreground)
                .background {
                    background
                        // `.off.background { filter: grayscale(1) }`
                        .grayscale(isOff ? 1 : 0)
                }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text(name))
    }

    // MARK: - Background

    private var background: some View {
        GeometryReader { proxy in
            // The artwork is as wide as the card is tall, the frontend's `_cardHeight`.
            let side = proxy.size.height
            ZStack(alignment: .trailing) {
                blockColor
                if hasArtwork, let artwork {
                    artwork
                        .resizable()
                        .scaledToFill()
                        .frame(width: side, height: side)
                        .clipped()
                    // The block colour fading out across the artwork, so the picture does not
                    // start with a hard vertical seam.
                    LinearGradient(
                        colors: [blockColor, blockColor.opacity(0)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: side)
                } else if let placeholder, !isOff || artwork == nil {
                    placeholder
                        .frame(width: proxy.size.width / 2, height: side)
                        .clipped()
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .trailing)
        }
    }

    // MARK: - Content

    private var content: some View {
        VStack(alignment: .leading, spacing: .zero) {
            topInfo
            if hasMedia {
                // `.title-controls { padding-top: 16px }`
                mediaInfo
                    .padding(.top, DesignSystem.Spaces.two)
                if hasControls {
                    controlsRow
                }
                if let progress {
                    progressBar(progress)
                }
            }
        }
        .padding(.top, Self.padding)
        .padding(.horizontal, Self.padding)
        // Without a progress bar the buttons reach the card's edge:
        // `.no-progress.player:not(.no-controls) { padding-bottom: 0 }`.
        .padding(.bottom, progress == nil && hasControls ? .zero : Self.padding)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var topInfo: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            MaterialDesignIconsImage(icon: icon, size: 24)
            Text(name)
                .font(.system(size: 14))
                .lineLimit(1)
            Spacer(minLength: Self.trailingSize - Self.padding)
        }
        // `.more-info { position: absolute; top: 4px; right: 4px }`: the button is placed from the
        // card's corner, not laid out in the row.
        .overlay(alignment: .topTrailing) {
            if let onMore {
                Button(action: onMore) {
                    MaterialDesignIconsImage(icon: .dotsVerticalIcon, size: Self.trailingIconSize)
                        .frame(width: Self.trailingSize, height: Self.trailingSize)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(HADesignSystemEnvironment.current.strings.moreInformation))
                .offset(
                    x: Self.padding - DesignSystem.Spaces.half,
                    y: DesignSystem.Spaces.half - Self.padding
                )
            }
        }
    }

    @ViewBuilder private var mediaInfo: some View {
        if title != nil || subtitle != nil {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                // With no title the description takes its place and its size.
                Text(title ?? subtitle ?? "")
                    // `hui-marquee { font-size: 1.2em }` over a 14px card.
                    .font(.system(size: 16.8))
                    .lineLimit(1)
                    .frame(minHeight: 21)
                if title != nil, let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.system(size: 14))
                        .lineLimit(1)
                        .frame(minHeight: 21)
                }
            }
        }
    }

    private var controlsRow: some View {
        HStack(spacing: .zero) {
            ForEach(controls) { control in
                button(
                    control,
                    size: control.isTransport ? Self.transportSize : Self.controlSize,
                    iconSize: control.isTransport ? Self.transportIconSize : Self.controlIconSize
                )
            }
            Spacer(minLength: .zero)
            ForEach(trailingControls) { control in
                button(control, size: Self.trailingSize, iconSize: Self.trailingIconSize)
            }
        }
        // `.controls { padding: 8px 8px 8px 0; margin-left: -12px }`, and no bottom padding
        // without a progress bar under it.
        .padding(.top, DesignSystem.Spaces.one)
        .padding(.bottom, progress == nil ? .zero : DesignSystem.Spaces.one)
        .padding(.trailing, DesignSystem.Spaces.one)
        .padding(.leading, -DesignSystem.Spaces.oneAndHalf)
    }

    /// Icon-only, so each carries its own label: without one VoiceOver announces
    /// indistinguishable "Button"s and there is no way to tell previous from next.
    private func button(_ control: HAMediaControl, size: CGFloat, iconSize: CGFloat) -> some View {
        Button(action: control.action) {
            MaterialDesignIconsImage(icon: control.icon, size: iconSize)
                .frame(width: size, height: size)
                .contentShape(Rectangle())
                .overlay(alignment: .topTrailing) {
                    if let badge = control.badge {
                        Text(badge)
                            .font(.system(size: 10))
                            .foregroundStyle(.white)
                            .padding(.horizontal, DesignSystem.Spaces.half)
                            .frame(minWidth: 16, minHeight: 16)
                            .background(Capsule().fill(FrontendColors.accentColor.color))
                    }
                }
        }
        .buttonStyle(.plain)
        .haHapticOnTap()
        .accessibilityLabel(Text(control.label))
    }

    private func progressBar(_ progress: Double) -> some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                // `--ha-slider-track-color: rgba(200, 200, 200, 0.5)`
                Capsule()
                    .fill(Color(red: 200 / 255, green: 200 / 255, blue: 200 / 255).opacity(0.5))
                Capsule()
                    .fill(palette?.foreground ?? FrontendColors.accentColor.color)
                    .frame(width: proxy.size.width * min(max(progress, 0), 1))
            }
            .contentShape(Rectangle())
            .onTapGesture { location in
                guard proxy.size.width > 0 else {
                    return
                }
                onSeek?(min(max(location.x / proxy.size.width, 0), 1))
            }
        }
        .frame(height: Self.trackHeight)
        .accessibilityHidden(true)
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAMediaControlCard(
            name: "Living room",
            title: "Speak to Me",
            subtitle: "Pink Floyd",
            controls: [
                HAMediaControl(id: "off", icon: .powerStandbyIcon, label: "Turn off") {},
                HAMediaControl(id: "previous", icon: .skipPreviousIcon, label: "Previous") {},
                HAMediaControl(id: "pause", icon: .pauseIcon, label: "Pause", isTransport: true) {},
                HAMediaControl(id: "next", icon: .skipNextIcon, label: "Next") {},
            ],
            trailingControls: [
                HAMediaControl(id: "browse", icon: .playBoxMultipleIcon, label: "Browse media") {},
            ],
            progress: 0.35,
            onMore: {}
        )
        // A pale block takes dark text, as the frontend's contrast rule decides.
        HAMediaControlCard(
            name: "Kitchen",
            title: "I Wanna Be A Hippy",
            subtitle: "Technohead",
            palette: ArtworkPalette(background: .yellow, foreground: .black),
            controls: [
                HAMediaControl(id: "play", icon: .playIcon, label: "Play", isTransport: true) {},
            ],
            progress: 0.1
        )
        HAMediaControlCard(
            name: "Kitchen speaker",
            isOff: true,
            controls: [HAMediaControl(id: "on", icon: .powerStandbyIcon, label: "Turn on") {}]
        )
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HAMediaControlCard: FrontendComponent {
    public static var frontendComponentName: String { "hui-media-control-card" }
    public static var frontendComponentVersion: String { "2026-12-11" }
}
#endif
