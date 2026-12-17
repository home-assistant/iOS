#if !os(watchOS)
import SwiftUI

/// The frontend's switch: an outlined track with a thumb that slides across it, both in the
/// primary colour while it is on. The SwiftUI counterpart of `ha-switch`, as a style for `Toggle`.
public struct HASwitchToggleStyle: ToggleStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reducesMotion

    private let width: CGFloat
    private let height: CGFloat
    private let thumbSize: CGFloat

    /// - Parameters:
    ///   - width: `--ha-switch-width`, the length of the track.
    ///   - height: `--ha-switch-size`, how tall the track is.
    ///   - thumbSize: `--ha-switch-thumb-size`.
    public init(width: CGFloat = 48, height: CGFloat = 24, thumbSize: CGFloat = 18) {
        self.width = width
        self.height = height
        self.thumbSize = thumbSize
    }

    private static var borderWidth: CGFloat { 1.5 }

    public func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: DesignSystem.Spaces.two) {
            configuration.label
            Capsule()
                .fill(configuration.isOn ? Color.haPrimaryNormalFill : Color.haNeutralQuietFill)
                .overlay {
                    Capsule().strokeBorder(
                        configuration.isOn ? Color.haPrimary : Color.haDisabled,
                        lineWidth: Self.borderWidth
                    )
                }
                .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                    Circle()
                        .fill(configuration.isOn ? Color.haPrimary : Color.haDisabled)
                        .frame(width: thumbSize, height: thumbSize)
                        .padding(.horizontal, (height - thumbSize) / 2)
                }
                .frame(width: width, height: height)
                .animation(HAStateTransition.animation(reducesMotion: reducesMotion), value: configuration.isOn)
                .opacity(isEnabled ? 1 : 0.5)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            guard isEnabled else { return }
            HADesignSystemEnvironment.current.playHaptic(.toggle)
            configuration.isOn.toggle()
        }
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }
}

public extension ToggleStyle where Self == HASwitchToggleStyle {
    /// The frontend's switch.
    static var haSwitch: HASwitchToggleStyle { HASwitchToggleStyle() }

    /// The smaller switch beside an entity's name: `ha-entity-toggle`'s `--ha-switch-width: 38px`,
    /// `--ha-switch-size: 20px` and `--ha-switch-thumb-size: 14px`.
    static var haEntitySwitch: HASwitchToggleStyle { HASwitchToggleStyle(width: 38, height: 20, thumbSize: 14) }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        Toggle("", isOn: .constant(true)).labelsHidden()
        Toggle("", isOn: .constant(false)).labelsHidden()
        Toggle("", isOn: .constant(true)).labelsHidden().disabled(true)
    }
    .toggleStyle(.haSwitch)
    .padding()
}

#Preview("Beside an entity") {
    VStack(spacing: DesignSystem.Spaces.two) {
        Toggle("", isOn: .constant(true)).labelsHidden()
        Toggle("", isOn: .constant(false)).labelsHidden()
    }
    .toggleStyle(.haEntitySwitch)
    .padding()
}

extension HASwitchToggleStyle: FrontendComponent {
    public static var frontendComponentName: String { "ha-switch" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
