#if os(tvOS)
import SwiftUI

/// The body of ``TVCardButtonStyle``: a view of its own because a style cannot read whether its
/// button has focus.
struct TVCardButtonBody: View {
    @Environment(\.isFocused) private var isFocused

    let configuration: ButtonStyleConfiguration
    let fill: Color?
    let cornerRadius: CGFloat
    var focus = TVCardFocus.light

    var body: some View {
        TVCardSurface(
            label: configuration.label,
            isFocused: isFocused,
            isPressed: configuration.isPressed,
            fill: fill,
            cornerRadius: cornerRadius,
            focus: focus
        )
    }
}

#Preview {
    Button("A card") {}
        .buttonStyle(TVCardButtonStyle())
}
#endif
