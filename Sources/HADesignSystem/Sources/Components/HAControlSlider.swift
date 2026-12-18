#if !os(watchOS)
import SwiftUI

/// The chunky track-and-bar slider the dashboard uses for brightness, volume and position. The
/// SwiftUI counterpart of the frontend's `ha-control-slider`.
///
/// Dragging anywhere on the track moves the value — the whole bar is the control, not a thumb on it.
/// The value maths lives in ``HASliderScale`` so it can be tested apart from the drawing.
public struct HAControlSlider: View {
    /// How the filled part of the track is drawn, the frontend's `SliderMode`.
    public enum Mode: String, CaseIterable, Sendable {
        /// Fills from the start of the track to the value. The default.
        case start
        /// Fills from the end of the track back to the value, for a value read as a remainder.
        case end
        /// Draws a marker at the value instead of a fill, for a position with no natural zero.
        case cursor
    }

    private let scale: HASliderScale
    private let mode: Mode
    private let vertical: Bool
    private let showsHandle: Bool
    private let isDisabled: Bool
    private let label: String?
    private let trackGradient: Gradient?
    private let tint: Color
    private let trackColor: Color
    private let thickness: CGFloat
    private let cornerRadius: CGFloat
    @Binding private var value: Double

    /// - Parameters:
    ///   - showsHandle: Draws a white grip inside the bar's leading edge, for a slider whose fill
    ///     colour is close to its track.
    ///   - trackGradient: Paints the track with a gradient instead of the flat recess, and drops the
    ///     fill. This is what the light colour-temperature feature is: the track itself is the
    ///     scale, from warm to cool, and a cursor marks where on it you are.
    ///   - tint: The fill, the frontend's `--control-slider-color`.
    ///   - trackColor: The recess behind the fill at 20%, `--control-slider-background`. A more-info
    ///     slider passes its state colour for both.
    ///   - thickness: 40 on a card; ``DesignSystem/StateControl/thickness`` in a more-info dialog.
    public init(
        value: Binding<Double>,
        scale: HASliderScale = HASliderScale(),
        mode: Mode = .start,
        vertical: Bool = false,
        showsHandle: Bool = false,
        isDisabled: Bool = false,
        label: String? = nil,
        trackGradient: Gradient? = nil,
        tint: Color = .haPrimary,
        trackColor: Color = .haDisabled,
        thickness: CGFloat = 40,
        cornerRadius: CGFloat = DesignSystem.CornerRadius.oneAndHalf
    ) {
        _value = value
        self.scale = scale
        self.mode = mode
        self.vertical = vertical
        self.showsHandle = showsHandle
        self.isDisabled = isDisabled
        self.label = label
        self.trackGradient = trackGradient
        self.tint = tint
        self.trackColor = trackColor
        self.thickness = thickness
        self.cornerRadius = cornerRadius
    }

    private static let cursorThickness: CGFloat = 14
    /// `--handle-size`: how thick the white grip on the bar is.
    private static let handleSize: CGFloat = 4

    /// `--handle-margin`: how far the grip sits from the bar's moving edge.
    private var handleMargin: CGFloat {
        thickness / 8
    }

    public var body: some View {
        GeometryReader { proxy in
            // Vertical sliders fill upwards, so the fraction is measured from the bottom.
            let length = vertical ? proxy.size.height : proxy.size.width
            let fraction = scale.percentage(for: value)

            ZStack(alignment: vertical ? .bottom : .leading) {
                if let trackGradient {
                    LinearGradient(
                        gradient: trackGradient,
                        startPoint: vertical ? .bottom : .leading,
                        endPoint: vertical ? .top : .trailing
                    )
                } else {
                    Rectangle()
                        .fill(trackColor.opacity(0.2))
                }
                // A gradient track *is* the scale, so only the cursor marks the value on it.
                if trackGradient == nil || mode == .cursor {
                    fill(length: length, fraction: fraction)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        guard !isDisabled else { return }
                        let position = vertical
                            ? 1 - (drag.location.y / length)
                            : drag.location.x / length
                        let dragged = scale.stepped(
                            scale.value(atPercentage: Swift.min(Swift.max(position, 0), 1))
                        )
                        if let haptic = HASliderHaptics.haptic(from: value, to: dragged, scale: scale) {
                            HADesignSystemEnvironment.current.playHaptic(haptic)
                        }
                        value = dragged
                    }
            )
        }
        .frame(
            width: vertical ? thickness : nil,
            height: vertical ? nil : thickness
        )
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .opacity(isDisabled ? 0.5 : 1)
        .accessibilityElement()
        .accessibilityLabel(optional: label)
        .accessibilityValue(Text("\(scale.stepped(value).formatted())"))
        .accessibilityAdjustableAction { direction in
            guard !isDisabled else { return }
            switch direction {
            case .increment: value = scale.stepped(value + scale.step)
            case .decrement: value = scale.stepped(value - scale.step)
            @unknown default: break
            }
        }
    }

    @ViewBuilder
    private func fill(length: CGFloat, fraction: Double) -> some View {
        switch mode {
        case .start, .end:
            let filled = mode == .end ? 1 - fraction : fraction
            // The bar always has room for its grip: `--slider-size` is the track less
            // `--handle-spacing`, so at zero the grip still shows.
            let spacing = showsHandle ? 2 * handleMargin + Self.handleSize : .zero
            let barLength = spacing + (length - spacing) * filled
            // `--slider-track-bar-border-radius`: the bar's own corners are small whatever the
            // track's are. Its far end is cut by the track's shape.
            RoundedRectangle(cornerRadius: min(cornerRadius, DesignSystem.CornerRadius.one))
                .fill(tint)
                // The grip belongs to the bar, so it is overlaid before the alignment frame below —
                // on that frame it would land at the end of the whole track instead.
                .overlay(alignment: handleAlignment) {
                    if showsHandle {
                        Capsule()
                            .fill(.white)
                            .frame(
                                width: vertical ? thickness / 2 : Self.handleSize,
                                height: vertical ? Self.handleSize : thickness / 2
                            )
                            .padding(vertical ? .vertical : .horizontal, handleMargin)
                    }
                }
                .frame(
                    width: vertical ? nil : barLength,
                    height: vertical ? barLength : nil
                )
                // `.end` fills back from the far edge to the value: what is left of the track
                // beyond it, anchored the other way. Its edge is then where the value is on the
                // track, which is where the finger is.
                .frame(
                    maxWidth: vertical ? nil : .infinity,
                    maxHeight: vertical ? .infinity : nil,
                    alignment: endAlignment
                )
        case .cursor:
            // A white grip with a dark bar through it, riding the track — checked against the
            // rendered `ha-control-slider`, whose cursor reads as a scrubber rather than as a
            // short length of fill.
            Capsule()
                .fill(.white)
                .overlay {
                    Capsule()
                        .fill(Color(uiColor: .label))
                        .frame(
                            width: vertical ? thickness / 4 : 2,
                            height: vertical ? 2 : thickness / 4
                        )
                }
                .frame(
                    width: vertical ? thickness - DesignSystem.Spaces.one : Self.cursorThickness,
                    height: vertical ? Self.cursorThickness : thickness - DesignSystem.Spaces.one
                )
                .offset(
                    x: vertical ? 0 : (length - Self.cursorThickness) * fraction,
                    y: vertical ? -(length - Self.cursorThickness) * fraction : 0
                )
                .frame(
                    maxWidth: vertical ? nil : .infinity,
                    maxHeight: vertical ? .infinity : nil,
                    alignment: vertical ? .bottom : .leading
                )
        }
    }

    /// `generateTiltSliderTrackBackgroundGradient`: 24 slats, each a little thicker than the one
    /// before it from the start of the track, the track a cover's tilt is set on. Passed as
    /// `trackGradient`, with the `.cursor` mode.
    public static func tiltSlats(color: Color) -> Gradient {
        let count = 24
        let minStrokeWidth = 0.2
        var stops: [Gradient.Stop] = []
        for index in 0 ..< count {
            let start = Double(index) / Double(count)
            let end = start
                + (Double(index) / Double(count * count)) * (1 - minStrokeWidth)
                + minStrokeWidth / Double(count)
            if index != 0 {
                stops.append(.init(color: .clear, location: start))
            }
            stops.append(.init(color: color, location: start))
            stops.append(.init(color: color, location: end))
            stops.append(.init(color: .clear, location: end))
        }
        return Gradient(stops: stops)
    }

    private var endAlignment: Alignment {
        switch (mode, vertical) {
        case (.end, false): .trailing
        case (.end, true): .top
        case (_, false): .leading
        case (_, true): .bottom
        }
    }

    private var handleAlignment: Alignment {
        switch (mode, vertical) {
        case (.end, false): .leading
        case (.end, true): .bottom
        case (_, false): .trailing
        case (_, true): .top
        }
    }
}

#Preview("Modes") {
    VStack(spacing: DesignSystem.Spaces.three) {
        ForEach(HAControlSlider.Mode.allCases, id: \.rawValue) { mode in
            HAControlSlider(value: .constant(60), mode: mode, label: mode.rawValue)
        }
    }
    .padding()
}

#Preview("Options") {
    VStack(spacing: DesignSystem.Spaces.three) {
        HAControlSlider(value: .constant(60), showsHandle: true, label: "With handle")
        HAControlSlider(value: .constant(60), isDisabled: true, label: "Disabled")
        HAControlSlider(
            value: .constant(60),
            scale: HASliderScale(inverted: true),
            label: "Inverted"
        )
        HStack(spacing: DesignSystem.Spaces.three) {
            HAControlSlider(value: .constant(60), vertical: true, label: "Vertical")
            HAControlSlider(value: .constant(60), mode: .end, vertical: true, label: "Vertical end")
        }
        .frame(height: 160)
    }
    .padding()
}

extension HAControlSlider: FrontendComponent {
    public static var frontendComponentName: String { "ha-control-slider" }
    public static var frontendComponentVersion: String { "2026-08-28" }
}

#endif
