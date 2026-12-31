#if os(tvOS)
import SwiftUI

/// Leaves the look of a button to its label, which knows whether it has focus.
struct TVPlainButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

#Preview {
    Button("A button") {}
        .buttonStyle(TVPlainButtonStyle())
}
#endif
