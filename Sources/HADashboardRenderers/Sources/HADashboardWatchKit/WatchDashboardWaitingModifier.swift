#if os(watchOS)
import SwiftUI

/// Draws a dashboard without colour while what it shows is not current, see `watchDashboardIsWaiting`.
struct WatchDashboardWaitingModifier: ViewModifier {
    @Environment(\.watchDashboardIsWaiting) private var isWaiting

    /// How long the colours take to come back once the server has answered.
    private static let colourDuration: TimeInterval = 0.35

    func body(content: Content) -> some View {
        content
            .saturation(Self.saturation(whileWaiting: isWaiting))
            .animation(.easeInOut(duration: Self.colourDuration), value: isWaiting)
    }

    /// How much of its colour a dashboard is drawn with: none while it waits for the server, all of it once
    /// the server has answered.
    static func saturation(whileWaiting isWaiting: Bool) -> Double {
        isWaiting ? 0 : 1
    }
}
#endif
