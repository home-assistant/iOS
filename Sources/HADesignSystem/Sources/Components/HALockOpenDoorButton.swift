#if !os(watchOS)
import HAIconic
import SwiftUI

/// A lock's "Open door" button as a card feature draws it: a button as wide as the card, that
/// asks to be sure in the warning colour, and once the door is open says so in place. The SwiftUI
/// counterpart of the frontend's `hui-lock-open-door-card-feature`.
///
/// Which of the three it shows is the caller's to say, as the steps and their timing are the
/// feature's.
public struct HALockOpenDoorButton: View {
    private let isConfirming: Bool
    private let isDone: Bool
    private let isDisabled: Bool
    private let thickness: CGFloat
    private let action: () -> Void

    /// - Parameters:
    ///   - isConfirming: Asks "Really open?" over the warning colour, after a first tap.
    ///   - isDone: Says the door is open instead of showing the button.
    ///   - thickness: `--feature-height`.
    public init(
        isConfirming: Bool = false,
        isDone: Bool = false,
        isDisabled: Bool = false,
        thickness: CGFloat = 40,
        action: @escaping () -> Void
    ) {
        self.isConfirming = isConfirming
        self.isDone = isDone
        self.isDisabled = isDisabled
        self.thickness = thickness
        self.action = action
    }

    private var strings: HADesignSystemEnvironment.Strings {
        HADesignSystemEnvironment.current.strings
    }

    public var body: some View {
        if isDone {
            Label {
                Text(strings.openDoorDone)
            } icon: {
                MaterialDesignIconsImage(icon: .checkIcon, size: 20)
            }
            // `.open-done`: `--ha-font-size-m`, medium, in the success colour, where the button was.
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Color.haSuccessColor)
            .frame(maxWidth: .infinity)
            .frame(height: thickness)
        } else {
            HAControlButtonGroup(thickness: thickness) {
                HAControlButton(
                    title: isConfirming ? strings.openDoorConfirm : strings.openDoor,
                    isDisabled: isDisabled,
                    tint: isConfirming ? .haWarningColor : nil,
                    action: action
                )
            }
        }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HALockOpenDoorButton {}
        HALockOpenDoorButton(isConfirming: true) {}
        HALockOpenDoorButton(isDone: true) {}
        HALockOpenDoorButton(isDisabled: true) {}
    }
    .padding()
}

extension HALockOpenDoorButton: FrontendComponent {
    public static var frontendComponentName: String {
        "hui-lock-open-door-card-feature"
    }

    public static var frontendComponentVersion: String {
        "2026-12-18"
    }
}

#endif
