#if !os(watchOS)
import SwiftUI

/// How a row of a list answers a press: it dims, as the frontend's ripple tints it.
struct HAListItemButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .overlay(Color(uiColor: .label).opacity(configuration.isPressed ? 0.08 : 0))
            .onChange(of: configuration.isPressed) { isPressed in
                if isPressed {
                    HADesignSystemEnvironment.current.playHaptic(.tap)
                }
            }
    }
}
#endif
