#if !os(watchOS)
import HAIconic
import SwiftUI

/// The control that turns an entity on and off beside its name: a switch, or two buttons where
/// the entity's state is only assumed and "on" and "off" both have to stay within reach. The
/// SwiftUI counterpart of the frontend's `ha-entity-toggle`.
public struct HAEntityToggle: View {
    private let isOn: Bool
    private let isAssumed: Bool
    private let isStateKnown: Bool
    private let isDisabled: Bool
    private let label: String
    private let turnOnLabel: String
    private let turnOffLabel: String
    private let onChange: (Bool) -> Void

    private static let buttonSize: CGFloat = 40
    private static let iconSize: CGFloat = 24

    /// - Parameters:
    ///   - isAssumed: The entity cannot say what state it is in. Two buttons replace the switch.
    ///   - isStateKnown: Whether the entity has a state at all. With none, the two buttons show
    ///     and neither is lit.
    ///   - label: What the switch is called for assistive technologies: "Toggle Kitchen".
    public init(
        isOn: Bool,
        isAssumed: Bool = false,
        isStateKnown: Bool = true,
        isDisabled: Bool = false,
        label: String,
        turnOnLabel: String,
        turnOffLabel: String,
        onChange: @escaping (Bool) -> Void
    ) {
        self.isOn = isOn
        self.isAssumed = isAssumed
        self.isStateKnown = isStateKnown
        self.isDisabled = isDisabled
        self.label = label
        self.turnOnLabel = turnOnLabel
        self.turnOffLabel = turnOffLabel
        self.onChange = onChange
    }

    public var body: some View {
        if isAssumed || !isStateKnown {
            HStack(spacing: .zero) {
                button(.flashOffIcon, label: turnOffLabel, isActive: !isOn && isStateKnown) { onChange(false) }
                button(.flashIcon, label: turnOnLabel, isActive: isOn) { onChange(true) }
            }
            .disabled(isDisabled)
        } else {
            // The switch's style draws its label beside it, and this one is only read out.
            Toggle("", isOn: Binding(get: { isOn }, set: { onChange($0) }))
                .labelsHidden()
                .toggleStyle(.haEntitySwitch)
                .disabled(isDisabled)
                .accessibilityLabel(label)
        }
    }

    /// `ha-icon-button`, lit in the primary colour while it is the state the entity is in.
    private func button(
        _ icon: MaterialDesignIcons,
        label: String,
        isActive: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            MaterialDesignIconsImage(icon: icon, size: Self.iconSize)
                .foregroundStyle(isActive ? Color.haPrimary : Color(uiColor: .label))
                .frame(width: Self.buttonSize, height: Self.buttonSize)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .haHapticOnTap()
        .accessibilityLabel(label)
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAEntityToggle(isOn: true, label: "Toggle", turnOnLabel: "Turn on", turnOffLabel: "Turn off") { _ in }
        HAEntityToggle(isOn: false, label: "Toggle", turnOnLabel: "Turn on", turnOffLabel: "Turn off") { _ in }
        HAEntityToggle(
            isOn: true,
            isAssumed: true,
            label: "Toggle",
            turnOnLabel: "Turn on",
            turnOffLabel: "Turn off"
        ) { _ in }
        HAEntityToggle(
            isOn: false,
            isStateKnown: false,
            label: "Toggle",
            turnOnLabel: "Turn on",
            turnOffLabel: "Turn off"
        ) { _ in }
    }
    .padding()
}

extension HAEntityToggle: FrontendComponent {
    public static var frontendComponentName: String { "ha-entity-toggle" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
