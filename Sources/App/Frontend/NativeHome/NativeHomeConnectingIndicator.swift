import SFSafeSymbols
import Shared
import SwiftUI

/// Stands a spinner in a bar item's place while what a dashboard draws was saved from the last
/// launch and the server has yet to answer: the "⋮" menu gives way to it, and comes back once the
/// server has.
///
/// The wait used to be said in a line above the dashboard's content, which moved the grid when it
/// went. In the bar nothing moves, and the dashboard is drawn without colour until then.
struct NativeHomeConnectingIndicator: ViewModifier {
    /// What is being waited for, for assistive technologies; `nil` once the server has answered.
    let message: String?

    func body(content: Content) -> some View {
        ZStack {
            if let message {
                ProgressView()
                    // A style of its own here would let the tabs' tint through.
                    .haSystemSpinners()
                    .accessibilityLabel(message)
                    .transition(.opacity.combined(with: .scale(scale: 0.8)))
            } else {
                content
                    .transition(.opacity.combined(with: .scale(scale: 0.8)))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: message == nil)
    }
}

#Preview {
    NavigationStack {
        Color.clear
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Image(systemSymbol: .ellipsis)
                        .modifier(NativeHomeConnectingIndicator(message: "Connecting…"))
                }
            }
    }
}
