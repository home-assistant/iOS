#if !os(watchOS)
import SwiftUI

/// How the `ha-control-*` buttons answer a touch: they dim while pressed, are felt when tapped (the
/// frontend's `forwardHaptic(this, "light")`), and are otherwise drawn
/// exactly as their label says. A disabled one keeps its fill, as in the frontend, where only the
/// glyph turns to `--disabled-text-color`; the system's plain style would fade the whole button.
public struct HAControlButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(Rectangle())
            // Felt as the finger lands. A gesture of its own on the label would take the tap
            // away from the button.
            .onChange(of: configuration.isPressed) { isPressed in
                if isPressed {
                    HADesignSystemEnvironment.current.playHaptic(.tap)
                }
            }
    }
}

public extension ButtonStyle where Self == HAControlButtonStyle {
    /// The touch response of the frontend's control buttons.
    static var haControl: HAControlButtonStyle { HAControlButtonStyle() }
}

#Preview {
    Button("Open") {}
        .padding()
        .background(Color.haDisabled.opacity(0.2))
        .buttonStyle(.haControl)
        .padding()
}
#endif
