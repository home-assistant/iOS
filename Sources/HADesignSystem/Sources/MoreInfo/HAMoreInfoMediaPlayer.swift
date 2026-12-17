#if !os(watchOS)
import HAIconic
import SwiftUI

/// A media player's more-info dialog: the artwork, what is playing, the track position, the
/// transport, the volume and a row of round buttons for stopping, browsing, grouping, source,
/// sound mode and power. The SwiftUI counterpart of the frontend's `more-info-media_player`.
///
/// Which buttons there are is the caller's to say, as the frontend computes them from what the
/// player supports and the state it is in. The artwork is a resolved `Image`, as
/// ``HAPictureCard`` takes one: the package fetches nothing.
public struct HAMoreInfoMediaPlayer: View {
    /// One of the round buttons under the volume: it does something, or opens a menu.
    public enum RowItem: Identifiable {
        case command(HAMoreInfoCommand)
        case select(HAMoreInfoSelect)

        public var id: String {
            switch self {
            case let .command(command): command.id
            case let .select(select): select.id
            }
        }
    }

    private let state: String
    private let artwork: Image?
    private let isPlaying: Bool
    private let title: String?
    private let artist: String?
    private let position: Double
    private let duration: Double?
    private let canSeek: Bool
    private let onSeek: (Double) -> Void
    private let leadingControls: [HAMoreInfoCommand?]
    private let mainControls: [HAMoreInfoCommand]
    private let trailingControls: [HAMoreInfoCommand?]
    private let volume: Binding<Double>?
    private let showsVolumeIcon: Bool
    private let isMuted: Binding<Bool>?
    private let onVolumeDown: (() -> Void)?
    private let onVolumeUp: (() -> Void)?
    private let row: [RowItem]
    private let isUnavailable: Bool

    /// - Parameters:
    ///   - state: Written in the artwork's place for a player out of reach: "Unavailable".
    ///   - position: Seconds into the track, with `duration` the track's length. No bar without a
    ///     duration.
    ///   - onSeek: Called with the position the bar's thumb is released at.
    ///   - leadingControls: Repeat and previous track, in that order. A missing one leaves its
    ///     place empty, so the others stay where they are.
    ///   - mainControls: The filled buttons in the middle: play or pause, and stop when it is one
    ///     of them.
    ///   - trailingControls: Next track and shuffle, in that order.
    ///   - volume: 0–1, for a player that sets its volume; `onVolumeDown` and `onVolumeUp` for one
    ///     that only steps it.
    ///   - showsVolumeIcon: Draws a speaker before the volume of a player that cannot be muted.
    ///   - row: Stop, browse media, join, source, sound mode and power, as supported.
    public init(
        state: String,
        artwork: Image? = nil,
        isPlaying: Bool = false,
        title: String? = nil,
        artist: String? = nil,
        position: Double = 0,
        duration: Double? = nil,
        canSeek: Bool = true,
        onSeek: @escaping (Double) -> Void = { _ in },
        leadingControls: [HAMoreInfoCommand?] = [],
        mainControls: [HAMoreInfoCommand] = [],
        trailingControls: [HAMoreInfoCommand?] = [],
        volume: Binding<Double>? = nil,
        showsVolumeIcon: Bool = true,
        isMuted: Binding<Bool>? = nil,
        onVolumeDown: (() -> Void)? = nil,
        onVolumeUp: (() -> Void)? = nil,
        row: [RowItem] = [],
        isUnavailable: Bool = false
    ) {
        self.state = state
        self.artwork = artwork
        self.isPlaying = isPlaying
        self.title = title
        self.artist = artist
        self.position = position
        self.duration = duration
        self.canSeek = canSeek
        self.onSeek = onSeek
        self.leadingControls = leadingControls
        self.mainControls = mainControls
        self.trailingControls = trailingControls
        self.volume = volume
        self.showsVolumeIcon = showsVolumeIcon
        self.isMuted = isMuted
        self.onVolumeDown = onVolumeDown
        self.onVolumeUp = onVolumeUp
        self.row = row
        self.isUnavailable = isUnavailable
    }

    private var strings: HADesignSystemEnvironment.Strings { HADesignSystemEnvironment.current.strings }

    /// `.cover-container { height: 320px }` around a 240-point picture, which fills it while playing.
    private static let coverHeight: CGFloat = 320
    private static let restingCoverSize: CGFloat = 240
    /// `.bottom-controls { width: 320px }`.
    private static let controlsWidth: CGFloat = 320
    private static let iconButtonSize: CGFloat = 48
    /// `.center-control { --ha-button-height: 56px }`.
    private static let mainButtonHeight: CGFloat = 56

    private var coverSize: CGFloat { isPlaying ? Self.coverHeight : Self.restingCoverSize }
    private var hasTransport: Bool {
        !mainControls.isEmpty || leadingControls.contains { $0 != nil } || trailingControls.contains { $0 != nil }
    }

    public var body: some View {
        VStack(spacing: DesignSystem.Spaces.three) {
            Group {
                if let artwork, !isUnavailable {
                    artwork
                        .resizable()
                        .scaledToFill()
                        .frame(width: coverSize, height: coverSize)
                        .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.half))
                        .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
                        .accessibilityLabel(Text(title ?? state))
                } else {
                    RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.half)
                        .fill(Color.haSecondaryBackground)
                        .frame(width: Self.restingCoverSize, height: Self.restingCoverSize)
                        .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
                        .overlay {
                            if isUnavailable {
                                // `font-size: 1.5em`
                                Text(state)
                                    .font(.system(size: 21))
                            } else {
                                MaterialDesignIconsImage(icon: .musicNoteIcon, size: 36)
                            }
                        }
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .accessibilityLabel(Text(state))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: Self.coverHeight)

            if !isUnavailable {
                if title != nil || artist != nil {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                        if let title {
                            HAMarqueeText(title, speed: 30)
                                .font(.system(size: 20, weight: .bold))
                                .frame(height: 30)
                        }
                        if let artist {
                            HAMarqueeText(artist, speed: 30)
                                .font(.system(size: 16))
                                .foregroundStyle(Color(uiColor: .secondaryLabel))
                                .frame(height: 24)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    // `margin: var(--ha-space-2) 0 var(--ha-space-2) var(--ha-space-2)`
                    .padding(.vertical, DesignSystem.Spaces.one)
                    .padding(.leading, DesignSystem.Spaces.one)
                }

                if let duration, duration > 0 {
                    VStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                        HASlider(
                            value: position,
                            scale: HASliderScale(min: 0, max: duration, step: 1),
                            isDisabled: !canSeek,
                            label: strings.trackPosition,
                            onChange: onSeek
                        )
                        HStack {
                            Text(Self.formatted(position))
                            Spacer()
                            Text(Self.formatted(duration))
                        }
                        .font(.system(size: 11))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .monospacedDigit()
                    }
                }

                VStack(spacing: DesignSystem.Spaces.three) {
                    if hasTransport {
                        HStack(spacing: .zero) {
                            ForEach(Array(leadingControls.enumerated()), id: \.offset) { _, control in
                                iconButton(control)
                                Spacer(minLength: .zero)
                            }
                            HStack(spacing: DesignSystem.Spaces.one) {
                                ForEach(mainControls) { control in
                                    Button(action: control.action) {
                                        MaterialDesignIconsImage(icon: control.icon, size: 24)
                                            .foregroundStyle(Color.haOnPrimaryNormal)
                                            .padding(.horizontal, DesignSystem.Spaces.two)
                                            .frame(height: Self.mainButtonHeight)
                                            .background(Capsule().fill(Color.haPrimaryNormalFill))
                                    }
                                    .buttonStyle(.haControl)
                                    .disabled(control.isDisabled)
                                    .accessibilityLabel(Text(control.label))
                                }
                            }
                            ForEach(Array(trailingControls.enumerated()), id: \.offset) { _, control in
                                Spacer(minLength: .zero)
                                iconButton(control)
                            }
                        }
                    }
                    volumeRow
                    if !row.isEmpty {
                        HStack(spacing: .zero) {
                            ForEach(row) { item in
                                Group {
                                    switch item {
                                    case let .command(command):
                                        Button(action: command.action) {
                                            roundIcon(command.icon)
                                        }
                                        .buttonStyle(.haControl)
                                        .disabled(command.isDisabled)
                                        .accessibilityLabel(Text(command.label))
                                    case let .select(select):
                                        Menu {
                                            Picker(select.label, selection: Binding(
                                                get: { select.selection.wrappedValue },
                                                set: { option in
                                                    HADesignSystemEnvironment.current.playHaptic(.step)
                                                    select.selection.wrappedValue = option
                                                }
                                            )) {
                                                ForEach(select.options) { option in
                                                    Text(option.label).tag(Optional(option.id))
                                                }
                                            }
                                        } label: {
                                            roundIcon(select.icon)
                                        }
                                        .buttonStyle(.plain)
                                        .disabled(select.isDisabled)
                                        .accessibilityLabel(Text(select.label))
                                        .accessibilityValue(Text(
                                            select.options.first { $0.id == select.selection.wrappedValue }?.label ?? ""
                                        ))
                                    }
                                }
                                // `justify-content: space-around`
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }
                }
                .frame(maxWidth: Self.controlsWidth)
            }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var volumeRow: some View {
        if volume != nil || onVolumeDown != nil || onVolumeUp != nil {
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                if let isMuted {
                    smallButton(
                        isMuted.wrappedValue ? .volumeOffIcon : .volumeHighIcon,
                        label: isMuted.wrappedValue ? strings.unmute : strings.mute
                    ) {
                        isMuted.wrappedValue.toggle()
                    }
                } else if volume != nil, showsVolumeIcon {
                    MaterialDesignIconsImage(icon: .volumeHighIcon, size: 16)
                        .padding(DesignSystem.Spaces.half)
                }
                if let volume {
                    HASlider(
                        value: (volume.wrappedValue * 100).rounded(),
                        label: strings.volume,
                        onInput: { volume.wrappedValue = $0 / 100 },
                        onChange: { volume.wrappedValue = $0 / 100 }
                    )
                } else {
                    if let onVolumeDown {
                        smallButton(.volumeMinusIcon, label: strings.volumeDown, action: onVolumeDown)
                    }
                    if let onVolumeUp {
                        smallButton(.volumePlusIcon, label: strings.volumeUp, action: onVolumeUp)
                    }
                }
            }
            .padding(.horizontal, DesignSystem.Spaces.one)
        }
    }

    /// A transport button without a fill, or the space one would take.
    @ViewBuilder
    private func iconButton(_ control: HAMoreInfoCommand?) -> some View {
        if let control {
            Button(action: control.action) {
                MaterialDesignIconsImage(icon: control.icon, size: 24)
                    .frame(width: Self.iconButtonSize, height: Self.iconButtonSize)
                    .contentShape(Circle())
            }
            .buttonStyle(.haControl)
            .disabled(control.isDisabled)
            .accessibilityLabel(Text(control.label))
        } else {
            Color.clear.frame(width: Self.iconButtonSize, height: Self.iconButtonSize)
        }
    }

    /// `.volume ha-icon-button`: a 16-point glyph in a 32-point button.
    private func smallButton(_ icon: MaterialDesignIcons, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            MaterialDesignIconsImage(icon: icon, size: 16)
                .frame(width: 32, height: 32)
                .contentShape(Circle())
        }
        .buttonStyle(.haControl)
        .accessibilityLabel(Text(label))
    }

    private func roundIcon(_ icon: MaterialDesignIcons) -> some View {
        MaterialDesignIconsImage(icon: icon, size: 24)
            .foregroundStyle(Color.haOnNeutralQuiet)
            .frame(width: Self.iconButtonSize, height: Self.iconButtonSize)
            .background(Circle().fill(Color.haNeutralQuietFill))
    }

    /// `formatMediaTime`: minutes and seconds in two figures each, with hours once there are any.
    static func formatted(_ seconds: Double) -> String {
        let total = Int(Swift.max(seconds, 0))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let remainder = total % 60
        return hours > 0
            ? String(format: "%02d:%02d:%02d", hours, minutes, remainder)
            : String(format: "%02d:%02d", minutes, remainder)
    }
}

#Preview {
    ScrollView {
        HAMoreInfoMediaPlayer(
            state: "Playing",
            isPlaying: true,
            title: "Epic sax guy 10 hours",
            artist: "YouTube",
            position: 1840,
            duration: 36000,
            leadingControls: [
                HAMoreInfoCommand(id: "repeat", icon: .repeatIcon, label: "Repeat mode") {},
                HAMoreInfoCommand(id: "previous", icon: .skipPreviousIcon, label: "Previous track") {},
            ],
            mainControls: [HAMoreInfoCommand(id: "pause", icon: .pauseIcon, label: "Pause") {}],
            trailingControls: [
                HAMoreInfoCommand(id: "next", icon: .skipNextIcon, label: "Next track") {},
                nil,
            ],
            volume: .constant(0.6),
            isMuted: .constant(false),
            row: [
                .command(HAMoreInfoCommand(id: "browse", icon: .playBoxMultipleIcon, label: "Browse media") {}),
                .select(HAMoreInfoSelect(
                    id: "source",
                    label: "Source",
                    icon: .loginVariantIcon,
                    options: [.init(id: "tv", label: "TV"), .init(id: "radio", label: "Radio")],
                    selection: .constant("tv")
                )),
                .command(HAMoreInfoCommand(id: "off", icon: .powerIcon, label: "Turn off") {}),
            ]
        )
        .padding(DesignSystem.Spaces.three)
    }
}

extension HAMoreInfoMediaPlayer: FrontendComponent {
    public static var frontendComponentName: String { "more-info-media_player" }
    public static var frontendComponentVersion: String { "2026-10-12" }
}

#endif
