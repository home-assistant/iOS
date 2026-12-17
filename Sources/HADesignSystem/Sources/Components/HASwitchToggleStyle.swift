#if !os(watchOS)
import SwiftUI

/// The frontend's switch: an outlined track with a thumb that slides across it, both in the
/// primary colour while it is on. The SwiftUI counterpart of `ha-switch`, as a style for `Toggle`.
public struct HASwitchToggleStyle: ToggleStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reducesMotion

    public init() {}

    /// `--ha-switch-width`, `--ha-switch-size` and `--ha-switch-thumb-size`.
    static var width: CGFloat { 48 }
    static var height: CGFloat { 24 }
    static var thumbSize: CGFloat { 18 }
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
                        .frame(width: Self.thumbSize, height: Self.thumbSize)
                        .padding(.horizontal, (Self.height - Self.thumbSize) / 2)
                }
                .frame(width: Self.width, height: Self.height)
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

extension HASwitchToggleStyle: FrontendComponent {
    public static var frontendComponentName: String { "ha-switch" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
