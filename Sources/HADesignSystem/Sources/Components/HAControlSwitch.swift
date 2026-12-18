#if !os(watchOS)
import HAIconic
import SwiftUI

/// The dashboard's chunky switch: a half-width block that slides across a tinted track. The SwiftUI
/// counterpart of the frontend's `ha-control-switch`.
///
/// Unlike the platform toggle, this fills the space it is given — it is sized to sit in a tile
/// beside a slider, not at the end of a settings row. For the latter, use SwiftUI's `Toggle`.
public struct HAControlSwitch: View {
    private let vertical: Bool
    private let reversed: Bool
    private let iconOn: MaterialDesignIcons?
    private let iconOff: MaterialDesignIcons?
    private let isDisabled: Bool
    private let label: String?
    private let onColor: Color
    private let offColor: Color
    private let thickness: CGFloat
    private let cornerRadius: CGFloat
    private let padding: CGFloat
    private let iconSize: CGFloat
    @Binding private var isOn: Bool
    /// Where the block is along the track while a finger moves it, from its starting edge; `nil`
    /// when it rests at one end.
    @State private var dragOffset: CGFloat?
    /// Where the block was when the finger came down.
    @State private var dragStart: CGFloat = .zero

    /// A movement shorter than this is a tap, which toggles.
    private static let tapSlop: CGFloat = 4

    /// - Parameter reversed: Starts the block at the far end, so switching on moves it towards the
    ///   leading edge instead of away from it.
    public init(
        isOn: Binding<Bool>,
        vertical: Bool = false,
        reversed: Bool = false,
        iconOn: MaterialDesignIcons? = nil,
        iconOff: MaterialDesignIcons? = nil,
        isDisabled: Bool = false,
        label: String? = nil,
        onColor: Color = .haPrimary,
        offColor: Color = .haDisabled,
        thickness: CGFloat = 40,
        cornerRadius: CGFloat = DesignSystem.CornerRadius.oneAndHalf,
        padding: CGFloat = DesignSystem.Spaces.half,
        iconSize: CGFloat = 20
    ) {
        _isOn = isOn
        self.vertical = vertical
        self.reversed = reversed
        self.iconOn = iconOn
        self.iconOff = iconOff
        self.isDisabled = isDisabled
        self.label = label
        self.onColor = onColor
        self.offColor = offColor
        self.thickness = thickness
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.iconSize = iconSize
    }

    /// Switching on moves the block to the far end; `reversed` swaps which end that is.
    private func isFarEnd(on: Bool) -> Bool {
        on != reversed
    }

    public var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let length = max((vertical ? size.height : size.width) - padding * 2, .zero)
            // The block is half the track, as `.switch .button { width: 50% }` is — not a thumb.
            let travel = length / 2
            let resting = isFarEnd(on: isOn) ? travel : .zero
            let offset = dragOffset ?? resting
            // While dragged, the colours follow the side the block is on, as they will once let go.
            let showsOn = dragOffset.map { isFarEnd(on: true) == ($0 > travel / 2) } ?? isOn
            let tint = showsOn ? onColor : offColor
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(tint.opacity(0.2))
                RoundedRectangle(cornerRadius: cornerRadius - padding)
                    .fill(tint)
                    .overlay {
                        if let icon = showsOn ? iconOn : iconOff {
                            MaterialDesignIconsImage(icon: icon, size: iconSize)
                                .foregroundStyle(.white)
                        }
                    }
                    .frame(
                        width: vertical ? max(size.width - padding * 2, .zero) : travel,
                        height: vertical ? travel : max(size.height - padding * 2, .zero)
                    )
                    .offset(x: vertical ? .zero : offset, y: vertical ? offset : .zero)
                    .padding(padding)
            }
            .contentShape(Rectangle())
            // From the first touch, as the slider's: a sheet or a list around it does not take
            // the drag, and a touch that barely moves is a tap.
            .gesture(
                DragGesture(minimumDistance: .zero)
                    .onChanged { gesture in
                        guard !isDisabled else { return }
                        let translation = vertical ? gesture.translation.height : gesture.translation.width
                        if dragOffset == nil {
                            guard abs(translation) > Self.tapSlop else { return }
                            dragStart = resting
                        }
                        dragOffset = min(max(dragStart + translation, .zero), travel)
                    }
                    .onEnded { gesture in
                        guard !isDisabled else { return }
                        guard dragOffset != nil else {
                            set(!isOn)
                            return
                        }
                        let predicted = vertical
                            ? gesture.predictedEndTranslation.height
                            : gesture.predictedEndTranslation.width
                        let end = min(max(dragStart + predicted, .zero), travel)
                        let on = isFarEnd(on: true) == (end > travel / 2)
                        withAnimation(DesignSystem.Animation.easeInOutFaster) { dragOffset = nil }
                        if on != isOn {
                            set(on)
                        }
                    }
            )
        }
        .frame(
            width: vertical ? thickness : nil,
            height: vertical ? nil : thickness
        )
        .opacity(isDisabled ? 0.5 : 1)
        .accessibilityElement()
        .accessibilityLabel(optional: label)
        // `.isToggle` is iOS 17; the package targets 16, and a button trait plus an on/off value
        // reads the same way to VoiceOver on both.
        .accessibilityAddTraits(.isButton)
        .accessibilityValue(Text(isOn ? "1" : "0"))
        .accessibilityAction {
            guard !isDisabled else { return }
            set(!isOn)
        }
    }

    private func set(_ on: Bool) {
        HADesignSystemEnvironment.current.playHaptic(.toggle)
        withAnimation(DesignSystem.Animation.easeInOutFaster) { isOn = on }
    }
}

#Preview("Horizontal") {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAControlSwitch(isOn: .constant(true), label: "On")
        HAControlSwitch(isOn: .constant(false), label: "Off")
        HAControlSwitch(
            isOn: .constant(true),
            iconOn: .lightbulbOnIcon,
            iconOff: .lightbulbOutlineIcon,
            label: "With icons"
        )
        HAControlSwitch(isOn: .constant(true), reversed: true, label: "Reversed")
        HAControlSwitch(isOn: .constant(true), isDisabled: true, label: "Disabled")
    }
    .padding()
}

#Preview("Vertical") {
    HStack(spacing: DesignSystem.Spaces.three) {
        HAControlSwitch(isOn: .constant(true), vertical: true, label: "On")
        HAControlSwitch(isOn: .constant(false), vertical: true, label: "Off")
    }
    .frame(height: 160)
    .padding()
}

extension HAControlSwitch: FrontendComponent {
    public static var frontendComponentName: String {
        "ha-control-switch"
    }

    public static var frontendComponentVersion: String {
        "2026-08-28"
    }
}

#endif
