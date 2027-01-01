#if os(tvOS)
import SwiftUI

/// A card that does one thing when it is selected and another when Select is held on it.
///
/// It looks like a button with ``TVCardButtonStyle`` and is one to VoiceOver, but is not a `Button`:
/// on tvOS that takes the whole press for itself, and a long press on it is never reported.
struct TVHoldableCard<Label: View>: View {
    var fill: Color?
    var cornerRadius = TVDashboardMetrics.cornerRadius
    /// What holding does, for VoiceOver, which offers it as an action by name.
    let holdName: String
    let action: () -> Void
    let holdAction: () -> Void
    @ViewBuilder let label: Label

    @FocusState private var isFocused: Bool
    @State private var isPressed = false

    var body: some View {
        TVCardSurface(
            label: label,
            isFocused: isFocused,
            isPressed: isPressed,
            fill: fill,
            cornerRadius: cornerRadius
        )
        .focusable()
        .focused($isFocused)
        .onTapGesture(perform: action)
        .onLongPressGesture(minimumDuration: 0.5, perform: holdAction) { isPressed = $0 }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, action)
        .accessibilityAction(named: holdName, holdAction)
    }
}

#Preview {
    TVHoldableCard(holdName: "Details", action: {}, holdAction: {}) {
        Text(verbatim: "A card").padding(40)
    }
}
#endif
