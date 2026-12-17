#if !os(watchOS)
import SwiftUI

/// A row of square command buttons under a robot's status: start, stop, dock, locate.
///
/// Frontend counterpart: the `.buttons ha-control-button-group` that `more-info-vacuum` and
/// `more-info-lawn_mower` both render from their supported features.
public struct HAMoreInfoCommandBar: View {
    private let commands: [HAMoreInfoCommand]

    public init(_ commands: [HAMoreInfoCommand]) {
        self.commands = commands
    }

    /// `--control-button-group-thickness: 48px`, which is also each button's width.
    private static let buttonSize: CGFloat = 48

    public var body: some View {
        HAControlButtonGroup(thickness: Self.buttonSize) {
            ForEach(commands) { command in
                HAControlButton(
                    icon: command.icon,
                    label: command.label,
                    isDisabled: command.isDisabled,
                    size: Self.buttonSize,
                    // `--control-button-border-radius: var(--ha-border-radius-lg)`
                    cornerRadius: DesignSystem.CornerRadius.oneAndHalf,
                    action: command.action
                )
            }
        }
        // `.buttons > * { margin: var(--ha-space-2) }` around the group, and
        // `.buttons { margin-bottom: var(--ha-space-3) }` under it.
        .padding(.top, DesignSystem.Spaces.one)
        .padding(.bottom, DesignSystem.Spaces.one + DesignSystem.Spaces.oneAndHalf)
    }
}

#Preview {
    HAMoreInfoCommandBar([
        HAMoreInfoCommand(id: "start", icon: .playIcon, label: "Start") {},
        HAMoreInfoCommand(id: "stop", icon: .stopIcon, label: "Stop", isDisabled: true) {},
        HAMoreInfoCommand(id: "dock", icon: .homeImportOutlineIcon, label: "Return to dock") {},
    ])
    .padding()
}

extension HAMoreInfoCommandBar: FrontendComponent {
    public static var frontendComponentName: String { "more-info-vacuum" }
    public static var frontendComponentVersion: String { "2026-10-12" }
}

#endif
