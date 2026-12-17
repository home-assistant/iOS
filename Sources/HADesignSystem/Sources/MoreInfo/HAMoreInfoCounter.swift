#if !os(watchOS)
import SwiftUI

/// What a counter's details add under its row: the buttons that count up, count down and start
/// over. The SwiftUI counterpart of the frontend's `more-info-counter`.
public struct HAMoreInfoCounter: View {
    private let actions: [HAMoreInfoAction]

    /// - Parameter actions: Increment, decrement and reset, in that order, each disabled where
    ///   the counter is already at its end.
    public init(actions: [HAMoreInfoAction]) {
        self.actions = actions
    }

    public var body: some View {
        HAMoreInfoActionRow(actions: actions)
    }
}

#Preview {
    HAMoreInfoCounter(actions: [
        HAMoreInfoAction(id: "increment", title: "Increment") {},
        HAMoreInfoAction(id: "decrement", title: "Decrement", isDisabled: true) {},
        HAMoreInfoAction(id: "reset", title: "Reset") {},
    ])
    .padding()
}

extension HAMoreInfoCounter: FrontendComponent {
    public static var frontendComponentName: String { "more-info-counter" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
