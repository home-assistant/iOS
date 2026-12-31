#if os(tvOS)
import SwiftUI

/// The look of anything the remote can stop on: a card that lifts off the page and turns light when
/// focus is on it, as the system's own do.
///
/// What is inside reads ``SwiftUI/EnvironmentValues/isCardFocused`` to pick its text colours.
struct TVCardButtonStyle: ButtonStyle {
    /// The card's own colour at rest. `nil` for the theme's.
    var fill: Color?
    var cornerRadius = TVDashboardMetrics.cornerRadius
    var focus = TVCardFocus.light

    func makeBody(configuration: Configuration) -> some View {
        TVCardButtonBody(configuration: configuration, fill: fill, cornerRadius: cornerRadius, focus: focus)
    }
}

#Preview {
    HStack(spacing: 40) {
        Button("One") {}
        Button("Two") {}
    }
    .buttonStyle(TVCardButtonStyle())
}
#endif
